import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_routes.dart';
import '../../data/models/campus_bundle.dart';
import '../../data/models/event_item.dart';
import '../../data/models/timetable_item.dart';
import '../../data/repositories/campus_repository.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/device_service.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/settings_service.dart';
import 'app_state.dart';

class ScheduleExportResult {
  const ScheduleExportResult({
    required this.path,
    required this.itemCount,
  });

  final String path;
  final int itemCount;
}

class AppController extends ValueNotifier<AppState>
    with WidgetsBindingObserver {
  AppController({
    required this.campusRepository,
    required this.authService,
    required this.settingsService,
    required this.notificationService,
    required this.deviceService,
    required this.navigatorKey,
  }) : super(
         AppState(
           offlineMode: settingsService.offlineMode,
           notificationsEnabled: settingsService.notificationsEnabled,
           biometricsEnabled: settingsService.biometricsEnabled,
           themeMode: settingsService.themeMode,
           language: settingsService.language,
           userName: settingsService.userName,
           userAvatarUrl: settingsService.userAvatarUrl,
         ),
       );

  final CampusRepository campusRepository;
  final AuthService authService;
  final SettingsService settingsService;
  final NotificationService notificationService;
  final DeviceService deviceService;
  final GlobalKey<NavigatorState> navigatorKey;

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<dynamic>? _connectivitySubscription;
  Timer? _refreshTimer;

  Future<void> initialize() async {
    final startedAt = DateTime.now();
    WidgetsBinding.instance.addObserver(this);
    try {
      try {
        await notificationService.init(onTapPayload: handleNotificationPayload);
        await notificationService.requestPermissions();
      } catch (_) {
        // Ignore notification setup issues on unsupported platforms.
      }
      await _safeRefreshConnectivity();
      _listenConnectivity();

      var hasSession = false;
      var biometricsSupported = false;
      final storedUser = await authService.readStoredUser();

      try {
        hasSession = await authService
            .hasActiveSession()
            .timeout(const Duration(seconds: 3), onTimeout: () => false);
        biometricsSupported = await authService
            .canUseBiometrics()
            .timeout(const Duration(seconds: 3), onTimeout: () => false);
      } catch (_) {
        hasSession = false;
        biometricsSupported = false;
      }

      value = value.copyWith(
        biometricsSupported: biometricsSupported,
        userEmail: storedUser?.email ?? value.userEmail,
        userName: storedUser?.name ?? value.userName,
        userAvatarUrl: storedUser?.avatarUrl ?? value.userAvatarUrl,
      );

      await _ensureMinimumSplash(startedAt);
      if (hasSession) {
        value = value.copyWith(authStatus: AuthStatus.signedIn);
        await refreshCampusData(showLoader: true);
      } else {
        value = value.copyWith(authStatus: AuthStatus.signedOut);
      }
    } catch (_) {
      value = value.copyWith(authStatus: AuthStatus.signedOut);
    }
    _startBackgroundRefresh();
  }

  bool get canUseNetwork => value.hasInternet && !value.offlineMode;

  Future<void> login(String email, String password) async {
    value = value.copyWith(busy: true, clearErrorMessage: true);
    try {
      final result = await authService.loginWithEmailPassword(email, password);
      final user = result.user;
      await settingsService.setUserName(user.name);
      await settingsService.setUserAvatarUrl(user.avatarUrl);
      value = value.copyWith(
        authStatus: AuthStatus.signedIn,
        userEmail: user.email,
        userName: user.name,
        userAvatarUrl: user.avatarUrl,
        busy: false,
        clearErrorMessage: true,
      );
      unawaited(refreshCampusData(showLoader: false));
    } catch (e) {
      value = value.copyWith(errorMessage: e.toString(), busy: false);
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    value = value.copyWith(busy: true, clearErrorMessage: true);
    try {
      final result = await authService.signUp(
        name: name,
        email: email,
        password: password,
      );
      await settingsService.setUserName(result.user.name);
      await settingsService.setUserAvatarUrl(result.user.avatarUrl);
      value = value.copyWith(
        authStatus: AuthStatus.signedIn,
        userEmail: result.user.email,
        userName: result.user.name,
        userAvatarUrl: result.user.avatarUrl,
        busy: false,
        clearErrorMessage: true,
      );
      unawaited(refreshCampusData(showLoader: false));
    } catch (e) {
      value = value.copyWith(errorMessage: e.toString(), busy: false);
    }
  }

  Future<bool> loginWithBiometrics() async {
    value = value.copyWith(busy: true, clearErrorMessage: true);
    try {
      if (!value.biometricsEnabled) {
        value = value.copyWith(
          busy: false,
          errorMessage: 'Enable biometric login first in Settings.',
        );
        return false;
      }
      final success = await authService.authenticateWithBiometrics();
      if (!success) {
        value = value.copyWith(
          busy: false,
          errorMessage: 'Biometric authentication failed.',
        );
        return false;
      }
      value = value.copyWith(authStatus: AuthStatus.signedIn);
      await refreshCampusData(showLoader: true);
      return true;
    } catch (e) {
      value = value.copyWith(busy: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await authService.logout();
    value = value.copyWith(
      authStatus: AuthStatus.signedOut,
      currentTab: 0,
      clearErrorMessage: true,
      announcements: const [],
      events: const [],
      timetable: const [],
      clearLocation: true,
    );
  }

  Future<void> refreshCampusData({bool showLoader = false}) async {
    value = value.copyWith(busy: showLoader, clearErrorMessage: true);
    try {
      final bundle = await campusRepository.fetchCampusBundle(
        useNetwork: canUseNetwork,
      );
      final offlineEmptyMessage = !canUseNetwork && bundle.isEmpty
          ? 'No cached campus data yet. Go online once to download it.'
          : null;
      value = value.copyWith(
        announcements: bundle.announcements,
        events: bundle.events,
        timetable: bundle.timetable,
        lastSync: bundle.fetchedAt,
        busy: false,
        errorMessage: offlineEmptyMessage,
      );
    } catch (e) {
      value = value.copyWith(
        busy: false,
        errorMessage: 'Unable to load data. ${e.toString()}',
      );
    }
  }

  List<TimetableItem> get todaySchedule {
    final now = DateTime.now();
    return value.timetable
        .where(
          (item) =>
              item.start.year == now.year &&
              item.start.month == now.month &&
              item.start.day == now.day,
        )
        .toList();
  }

  List<EventItem> get upcomingEvents {
    final now = DateTime.now();
    return value.events.where((event) => event.start.isAfter(now)).toList();
  }

  List<EventItem> get registeredEvents {
    return value.events.where((event) => event.isRegistered).toList();
  }

  void setTab(int index) {
    value = value.copyWith(currentTab: index);
  }

  void setAnnouncementCategory(String category) {
    value = value.copyWith(announcementCategory: category);
  }

  Future<void> setOfflineMode(bool enabled) async {
    await settingsService.setOfflineMode(enabled);
    value = value.copyWith(
      offlineMode: enabled,
      errorMessage: enabled
          ? 'Offline mode enabled. Changes will be saved on this device.'
          : 'Offline mode disabled. Syncing saved changes...',
    );
    if (!enabled && value.hasInternet) {
      try {
        await _syncCachedOfflineChanges();
      } catch (e) {
        value = value.copyWith(
          errorMessage:
              'Could not sync offline changes yet. ${e.toString()}',
        );
      }
    }
    await refreshCampusData(showLoader: true);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await settingsService.setNotificationsEnabled(enabled);
    value = value.copyWith(notificationsEnabled: enabled);
  }

  Future<void> setBiometricsEnabled(bool enabled) async {
    if (enabled && !value.biometricsSupported) {
      value = value.copyWith(
        errorMessage: 'Biometric authentication is not available on this device.',
      );
      return;
    }
    await settingsService.setBiometricsEnabled(enabled);
    value = value.copyWith(biometricsEnabled: enabled);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await settingsService.setThemeMode(mode);
    value = value.copyWith(themeMode: mode);
  }

  Future<void> setLanguage(String language) async {
    await settingsService.setLanguage(language);
    value = value.copyWith(language: language);
  }

  Future<void> setUserName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final avatarUrl = _buildAvatarUrl(trimmed);
    await settingsService.setUserName(trimmed);
    await settingsService.setUserAvatarUrl(avatarUrl);
    value = value.copyWith(userName: trimmed, userAvatarUrl: avatarUrl);
  }

  Future<void> toggleAnnouncementPinned(int announcementId) async {
    final existing = value.announcements.where((item) => item.id == announcementId);
    if (existing.isEmpty) {
      return;
    }
    final shouldPin = !existing.first.isPinned;
    final optimistic = value.announcements.map((announcement) {
      if (announcement.id == announcementId) {
        return announcement.copyWith(isPinned: shouldPin);
      }
      return announcement;
    }).toList();
    final previous = value.announcements;
    value = value.copyWith(announcements: optimistic);

    try {
      if (canUseNetwork) {
        await campusRepository.setAnnouncementPinned(announcementId, shouldPin);
      }
      await _persistCurrentBundle();
    } catch (e) {
      value = value.copyWith(announcements: previous, errorMessage: e.toString());
    }
  }

  Future<void> toggleEventRegistration(int eventId) async {
    final existing = value.events.where((item) => item.id == eventId);
    if (existing.isEmpty) {
      return;
    }
    final shouldRegister = !existing.first.isRegistered;
    final updated = value.events.map((event) {
      if (event.id == eventId) {
        return event.copyWith(isRegistered: shouldRegister);
      }
      return event;
    }).toList();
    final previous = value.events;
    value = value.copyWith(events: updated);
    try {
      if (canUseNetwork) {
        await campusRepository.setEventRegistration(eventId, shouldRegister);
      }
      await _persistCurrentBundle();
    } catch (e) {
      value = value.copyWith(events: previous, errorMessage: e.toString());
    }
  }

  Future<void> attachEventPhoto({
    required int eventId,
    required ImageSource source,
  }) async {
    value = value.copyWith(clearErrorMessage: true);
    String? path;
    try {
      path = await deviceService.pickImage(source: source);
    } on PlatformException catch (e) {
      value = value.copyWith(
        errorMessage: e.message ?? 'Unable to open ${_imageSourceName(source)}.',
      );
      return;
    } catch (_) {
      value = value.copyWith(
        errorMessage: 'Unable to open ${_imageSourceName(source)}.',
      );
      return;
    }
    if (path == null) {
      value = value.copyWith(
        errorMessage: 'No photo selected from ${_imageSourceName(source)}.',
      );
      return;
    }
    final updated = value.events.map((event) {
      if (event.id == eventId) {
        return event.copyWith(notePhotoPath: path);
      }
      return event;
    }).toList();
    value = value.copyWith(events: updated, clearErrorMessage: true);
    final updatedEvent = updated.where((event) => event.id == eventId).first;
    if (canUseNetwork && updatedEvent.isRegistered) {
      try {
        await campusRepository.setEventRegistration(
          eventId,
          true,
          notePhotoPath: path,
        );
      } catch (e) {
        value = value.copyWith(errorMessage: e.toString());
      }
    }
    await _persistCurrentBundle();
  }

  Future<void> _syncCachedOfflineChanges() async {
    final cached = await campusRepository.loadCachedBundle();
    if (cached == null) {
      return;
    }

    for (final announcement in cached.announcements) {
      await campusRepository.setAnnouncementPinned(
        announcement.id,
        announcement.isPinned,
      );
    }

    for (final event in cached.events) {
      await campusRepository.setEventRegistration(
        event.id,
        event.isRegistered,
        notePhotoPath: event.notePhotoPath,
      );
    }
  }

  Future<void> scheduleClassReminder(TimetableItem item) async {
    if (!value.notificationsEnabled) {
      value = value.copyWith(
        errorMessage: 'Enable notifications in Settings first.',
      );
      return;
    }

    final trigger = item.start.subtract(const Duration(minutes: 10));
    await notificationService.scheduleReminder(
      id: 1000 + item.id,
      title: 'Upcoming Class',
      body: '${item.course} starts in 10 minutes (${item.room})',
      dateTime: trigger,
      payload: 'schedule:${item.id}',
    );
  }

  Future<ScheduleExportResult> exportScheduleAsJson() async {
    if (value.timetable.isEmpty) {
      throw Exception('There is no schedule data to export yet.');
    }

    final directory = await _resolveExportDirectory();
    final formattedDate = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final exportDirectory = Directory('${directory.path}/smart_campus_exports');
    if (!await exportDirectory.exists()) {
      await exportDirectory.create(recursive: true);
    }

    final file = File('${exportDirectory.path}/schedule_$formattedDate.json');
    final payload = {
      'exportedAt': DateTime.now().toIso8601String(),
      'itemCount': value.timetable.length,
      'timetable': value.timetable.map((item) => item.toJson()).toList(),
    };
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
      flush: true,
    );
    value = value.copyWith(clearErrorMessage: true);
    return ScheduleExportResult(
      path: file.path,
      itemCount: value.timetable.length,
    );
  }

  Future<Directory> _resolveExportDirectory() async {
    if (Platform.isAndroid) {
      final externalDirectory = await getExternalStorageDirectory();
      if (externalDirectory != null) {
        return externalDirectory;
      }
    }
    return getApplicationDocumentsDirectory();
  }

  Future<void> updateCurrentLocation() async {
    value = value.copyWith(locating: true, clearErrorMessage: true);
    final position = await deviceService.getCurrentLocation();
    if (position == null) {
      value = value.copyWith(
        locating: false,
        errorMessage:
            'Location permission is denied or device location is disabled.',
      );
      return;
    }
    value = value.copyWith(locating: false, currentLocation: position);
  }

  Future<void> handleNotificationPayload(String payload) async {
    if (payload.startsWith('schedule:')) {
      setTab(1);
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.shell,
        (route) => false,
      );
      return;
    }
    if (payload.startsWith('event:')) {
      final id = int.tryParse(payload.split(':').last);
      if (id == null) {
        return;
      }
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.shell,
        (route) => false,
      );
      navigatorKey.currentState?.pushNamed(
        AppRoutes.eventDetail,
        arguments: id,
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && value.authStatus == AuthStatus.signedIn) {
      unawaited(refreshCampusData());
    }
  }

  Future<void> _persistCurrentBundle() {
    return campusRepository.persistBundle(
      CampusBundle(
        announcements: value.announcements,
        events: value.events,
        timetable: value.timetable,
        fetchedAt: value.lastSync ?? DateTime.now(),
        fromCache: true,
      ),
    );
  }

  void _startBackgroundRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(minutes: 15), (_) async {
      if (value.authStatus == AuthStatus.signedIn && canUseNetwork) {
        await refreshCampusData();
      }
    });
  }

  Future<void> _refreshConnectivity() async {
    final raw = await _connectivity.checkConnectivity();
    final hasInternet = _resolveConnectivity(raw);
    value = value.copyWith(hasInternet: hasInternet);
  }

  Future<void> _safeRefreshConnectivity() async {
    try {
      await _refreshConnectivity().timeout(const Duration(seconds: 3));
    } catch (_) {
      value = value.copyWith(hasInternet: true);
    }
  }

  Future<void> _ensureMinimumSplash(DateTime startedAt) async {
    const minimum = Duration(milliseconds: 2200);
    final elapsed = DateTime.now().difference(startedAt);
    if (elapsed >= minimum) {
      return;
    }
    await Future<void>.delayed(minimum - elapsed);
  }

  void _listenConnectivity() {
    _connectivitySubscription?.cancel();
    try {
      _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
        (dynamic raw) {
          final hasInternet = _resolveConnectivity(raw);
          value = value.copyWith(hasInternet: hasInternet);
        },
        onError: (_) {
          value = value.copyWith(hasInternet: true);
        },
      );
    } catch (_) {
      value = value.copyWith(hasInternet: true);
    }
  }

  bool _resolveConnectivity(dynamic raw) {
    if (raw is ConnectivityResult) {
      return raw != ConnectivityResult.none;
    }
    if (raw is List<ConnectivityResult>) {
      return raw.any((result) => result != ConnectivityResult.none);
    }
    return true;
  }

  String _buildAvatarUrl(String seed) {
    final encoded = Uri.encodeComponent(seed);
    return 'https://api.dicebear.com/7.x/avataaars/png?seed=$encoded';
  }

  String _imageSourceName(ImageSource source) {
    return source == ImageSource.camera ? 'camera' : 'gallery';
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _connectivitySubscription?.cancel();
    _refreshTimer?.cancel();
    super.dispose();
  }
}

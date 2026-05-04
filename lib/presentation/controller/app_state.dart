import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/models/announcement.dart';
import '../../data/models/event_item.dart';
import '../../data/models/timetable_item.dart';

enum AuthStatus { checking, signedOut, signedIn }

class AppState {
  const AppState({
    this.authStatus = AuthStatus.checking,
    this.busy = false,
    this.errorMessage,
    this.offlineMode = false,
    this.hasInternet = true,
    this.notificationsEnabled = true,
    this.biometricsEnabled = false,
    this.biometricsSupported = false,
    this.themeMode = ThemeMode.system,
    this.language = 'English',
    this.currentTab = 0,
    this.announcements = const [],
    this.events = const [],
    this.timetable = const [],
    this.lastSync,
    this.userName = 'Ahmed Benali',
    this.userEmail = 'student@university.edu',
    this.userAvatarUrl =
        'https://api.dicebear.com/7.x/avataaars/png?seed=Ahmed%20Benali',
    this.currentLocation,
    this.locating = false,
    this.announcementCategory = 'All',
  });

  final AuthStatus authStatus;
  final bool busy;
  final String? errorMessage;
  final bool offlineMode;
  final bool hasInternet;
  final bool notificationsEnabled;
  final bool biometricsEnabled;
  final bool biometricsSupported;
  final ThemeMode themeMode;
  final String language;
  final int currentTab;
  final List<Announcement> announcements;
  final List<EventItem> events;
  final List<TimetableItem> timetable;
  final DateTime? lastSync;
  final String userName;
  final String userEmail;
  final String userAvatarUrl;
  final Position? currentLocation;
  final bool locating;
  final String announcementCategory;

  bool get isOfflineBannerVisible => offlineMode || !hasInternet;

  AppState copyWith({
    AuthStatus? authStatus,
    bool? busy,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? offlineMode,
    bool? hasInternet,
    bool? notificationsEnabled,
    bool? biometricsEnabled,
    bool? biometricsSupported,
    ThemeMode? themeMode,
    String? language,
    int? currentTab,
    List<Announcement>? announcements,
    List<EventItem>? events,
    List<TimetableItem>? timetable,
    DateTime? lastSync,
    String? userName,
    String? userEmail,
    String? userAvatarUrl,
    Position? currentLocation,
    bool clearLocation = false,
    bool? locating,
    String? announcementCategory,
  }) {
    return AppState(
      authStatus: authStatus ?? this.authStatus,
      busy: busy ?? this.busy,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      offlineMode: offlineMode ?? this.offlineMode,
      hasInternet: hasInternet ?? this.hasInternet,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      biometricsSupported: biometricsSupported ?? this.biometricsSupported,
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      currentTab: currentTab ?? this.currentTab,
      announcements: announcements ?? this.announcements,
      events: events ?? this.events,
      timetable: timetable ?? this.timetable,
      lastSync: lastSync ?? this.lastSync,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userAvatarUrl: userAvatarUrl ?? this.userAvatarUrl,
      currentLocation: clearLocation
          ? null
          : (currentLocation ?? this.currentLocation),
      locating: locating ?? this.locating,
      announcementCategory: announcementCategory ?? this.announcementCategory,
    );
  }
}

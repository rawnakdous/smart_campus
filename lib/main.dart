import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/smart_campus_app.dart';
import 'data/repositories/campus_repository.dart';
import 'data/services/api_service.dart';
import 'data/services/auth_service.dart';
import 'data/services/cache_service.dart';
import 'data/services/device_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/settings_service.dart';
import 'presentation/controller/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  final cacheService = CacheService();
  await cacheService.init();
  final prefs = await SharedPreferences.getInstance();

  final navigatorKey = GlobalKey<NavigatorState>();
  final authService = AuthService();

  final controller = AppController(
    campusRepository: CampusRepository(
      apiService: ApiService(authService: authService),
      cacheService: cacheService,
    ),
    authService: authService,
    settingsService: SettingsService(prefs),
    notificationService: NotificationService(),
    deviceService: DeviceService(),
    navigatorKey: navigatorKey,
  );

  runApp(SmartCampusApp(controller: controller, navigatorKey: navigatorKey));
  unawaited(controller.initialize());
}

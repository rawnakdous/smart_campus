import 'package:flutter/material.dart';

import '../core/constants/app_routes.dart';
import '../presentation/screens/announcements_screen.dart';
import '../presentation/screens/event_detail_screen.dart';
import '../presentation/screens/login_screen.dart';
import '../presentation/screens/main_shell_screen.dart';
import '../presentation/screens/signup_screen.dart';

class AppRouter {
  const AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.shell:
        return MaterialPageRoute<void>(
          builder: (_) => const MainShellScreen(),
          settings: settings,
        );
      case AppRoutes.announcements:
        return MaterialPageRoute<void>(
          builder: (_) => const AnnouncementsScreen(),
          settings: settings,
        );
      case AppRoutes.login:
        return MaterialPageRoute<void>(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      case AppRoutes.signup:
        return MaterialPageRoute<void>(
          builder: (_) => const SignUpScreen(),
          settings: settings,
        );
      case AppRoutes.eventDetail:
        final id = settings.arguments is int ? settings.arguments as int : -1;
        return MaterialPageRoute<void>(
          builder: (_) => EventDetailScreen(eventId: id),
          settings: settings,
        );
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const MainShellScreen(),
          settings: settings,
        );
    }
  }
}

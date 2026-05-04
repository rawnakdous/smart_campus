import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../presentation/controller/app_controller.dart';
import '../presentation/controller/app_state.dart';
import '../presentation/screens/login_screen.dart';
import '../presentation/screens/main_shell_screen.dart';
import '../presentation/screens/splash_screen.dart';
import 'app_scope.dart';
import 'router.dart';

class SmartCampusApp extends StatelessWidget {
  const SmartCampusApp({
    required this.controller,
    required this.navigatorKey,
    super.key,
  });

  final AppController controller;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, state, _) {
          return MaterialApp(
            title: 'SmartCampus Companion',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: state.themeMode,
            navigatorKey: navigatorKey,
            onGenerateRoute: AppRouter.onGenerateRoute,
            builder: (context, child) {
              if (child == null) {
                return const SizedBox.shrink();
              }
              final width = MediaQuery.of(context).size.width;
              if (width <= 520) {
                return child;
              }
              return Container(
                color: const Color(0xFF060E27),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: SizedBox(width: 430, child: child),
                  ),
                ),
              );
            },
            home: _resolveHome(state),
          );
        },
      ),
    );
  }

  Widget _resolveHome(AppState state) {
    switch (state.authStatus) {
      case AuthStatus.checking:
        return const SplashScreen();
      case AuthStatus.signedOut:
        return const LoginScreen();
      case AuthStatus.signedIn:
        return const MainShellScreen();
    }
  }
}

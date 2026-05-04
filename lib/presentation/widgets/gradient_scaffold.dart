import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';

class GradientScaffold extends StatelessWidget {
  const GradientScaffold({
    required this.child,
    super.key,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.extendBody = false,
    this.safeArea = true,
  });

  final Widget child;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool extendBody;
  final bool safeArea;

  @override
  Widget build(BuildContext context) {
    final body = Container(
      decoration: const BoxDecoration(gradient: AppPalette.appGradient),
      child: safeArea ? SafeArea(child: child) : child,
    );

    return Scaffold(
      extendBody: extendBody,
      appBar: appBar,
      backgroundColor: Colors.transparent,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: body,
    );
  }
}


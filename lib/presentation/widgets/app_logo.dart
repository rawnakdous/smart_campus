import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 86});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: size * 0.62,
          height: size * 0.62,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.18),
            gradient: const LinearGradient(
              colors: [AppPalette.deepBlue, AppPalette.mint],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Icon(
            Icons.apartment_rounded,
            color: Colors.white,
            size: size * 0.34,
          ),
        ),
      ),
    );
  }
}

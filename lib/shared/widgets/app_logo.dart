import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Displays the application brand logo mark.
///
/// Replace the icon container with `Image.asset('assets/images/logo.png')`
/// once a custom brand image asset is added.
class AppLogo extends StatelessWidget {
  const AppLogo({
    this.size = 64,
    this.backgroundColor = Colors.white,
    this.iconColor = AppColors.greenBackground,
    this.borderRadius,
    super.key,
  });

  final double size;
  final Color backgroundColor;
  final Color iconColor;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius ?? size * 0.25),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.home_work_rounded,
        size: size * 0.52,
        color: iconColor,
      ),
    );
  }
}

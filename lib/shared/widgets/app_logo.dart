import 'package:flutter/material.dart';

import '../../core/config/env_config.dart';
import '../../core/theme/app_spacing.dart';
import '../extensions/context_extensions.dart';

/// Displays the application brand logo and optional title.
///
/// Replace the icon container with `Image.asset('assets/images/logo.png')`
/// once a custom brand image asset is added.
class AppLogo extends StatelessWidget {
  const AppLogo({
    this.size = 96,
    this.showTitle = true,
    super.key,
  });

  final double size;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primary,
                colorScheme.secondary,
              ],
            ),
            borderRadius: BorderRadius.circular(size * 0.25),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(
            Icons.home_work_rounded,
            size: size * 0.52,
            color: colorScheme.onPrimary,
          ),
        ),
        if (showTitle) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            EnvConfig.appName,
            style: context.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ],
    );
  }
}

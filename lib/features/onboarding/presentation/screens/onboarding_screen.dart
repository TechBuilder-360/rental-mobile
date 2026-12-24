import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_logo.dart';

/// Welcome / onboarding screen introducing Santa and linking to registration and login.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({
    this.onCreateAccount,
    this.onLogIn,
    super.key,
  });

  final VoidCallback? onCreateAccount;
  final VoidCallback? onLogIn;

  static const _features = <_OnboardingFeature>[
    _OnboardingFeature(
      icon: Icons.savings_outlined,
      label: 'Rent savings with smart monthly targets',
    ),
    _OnboardingFeature(
      icon: Icons.verified_user_outlined,
      label: 'Only verified landlords and properties',
    ),
    _OnboardingFeature(
      icon: Icons.apartment_rounded,
      label: 'Tenancies, units and agents in one place',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.greenBackground,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.greenBackground,
                AppColors.greenBackgroundDeep,
              ],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        40,
                        AppSpacing.lg,
                        AppSpacing.xl,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const AppLogo(
                                size: 64,
                                backgroundColor: Colors.white,
                                iconColor: AppColors.greenBackground,
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              const Text(
                                'Santa',
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w800,
                                  height: 1.15,
                                  letterSpacing: -0.9,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 288,
                                ),
                                child: Text(
                                  'Save toward your rent, little by little — and pay your landlord in one tap.',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w400,
                                    height: 1.375,
                                    color: Colors.white.withValues(alpha: 0.90),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 40),
                              for (var i = 0; i < _features.length; i++) ...[
                                _OnboardingFeatureRow(feature: _features[i]),
                                if (i < _features.length - 1)
                                  const SizedBox(height: AppSpacing.md),
                              ],
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(
                                  height: 52,
                                  child: FilledButton(
                                    onPressed:
                                        onCreateAccount ??
                                        () => context.push(RoutePaths.register),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: AppColors.greenTextDeep,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusLg,
                                        ),
                                      ),
                                      textStyle: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    child: const Text('Create account'),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                SizedBox(
                                  height: 52,
                                  child: OutlinedButton(
                                    onPressed:
                                        onLogIn ??
                                        () => context.push(RoutePaths.login),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: BorderSide(
                                        color: Colors.white.withValues(
                                          alpha: 0.40,
                                        ),
                                      ),
                                      overlayColor: Colors.white.withValues(
                                        alpha: 0.10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusLg,
                                        ),
                                      ),
                                      textStyle: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    child: const Text('Log in'),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  'Payments are processed by a licensed payment provider. Santa is not a bank.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11,
                                    height: 1.4,
                                    color: Colors.white.withValues(alpha: 0.75),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingFeature {
  const _OnboardingFeature({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}

class _OnboardingFeatureRow extends StatelessWidget {
  const _OnboardingFeatureRow({required this.feature});

  final _OnboardingFeature feature;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          alignment: Alignment.center,
          child: Icon(
            feature.icon,
            size: 18,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            feature.label,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

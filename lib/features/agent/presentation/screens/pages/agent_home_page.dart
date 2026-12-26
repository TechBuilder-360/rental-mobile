import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../shared/extensions/context_extensions.dart';

/// Agent Home tab displaying commission metrics, latest placement, and open vacancies.
class AgentHomePage extends StatelessWidget {
  const AgentHomePage({
    required this.onBrowseVacancies,
    this.now,
    super.key,
  });

  /// Optional timestamp override for testing time-of-day greetings.
  final DateTime? now;
  final VoidCallback onBrowseVacancies;

  static const _agentFirstName = 'Sam';
  static const _commissionEarned = 75000;
  static const _renterRating = '4.8 / 5';

  static const _latestPlacement = _PlacementSummary(
    tenant: 'Ada Okafor',
    unit: '4C',
    property: 'Palmview Apartments',
    annualRent: 1200000,
    commission: 75000,
  );

  static const _vacantUnits = <_VacantUnit>[
    _VacantUnit(
      id: 'B204',
      property: 'Palmview Apartments',
      type: '2 Bedroom Flat',
      rent: 1200000,
      status: 'Vacant',
    ),
    _VacantUnit(
      id: 'C102',
      property: 'Palmview Apartments',
      type: '1 Bedroom Studio',
      rent: 850000,
      status: 'Vacant',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;
    final colorScheme = context.colorScheme;
    final topInset = MediaQuery.paddingOf(context).top;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final greeting = _greetingForTime(now ?? DateTime.now());

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(20, topInset + 24, 20, 32),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Agent dashboard',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.82),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '$greeting, $_agentFirstName',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _AgentStatCard(
                          icon: Icons.wallet_outlined,
                          label: 'Commission earned',
                          value: _formatNaira(_commissionEarned),
                          cardColor: cardColor,
                          borderColor: borderColor,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _AgentStatCard(
                          icon: Icons.star_outline_rounded,
                          label: 'Renter rating',
                          value: _renterRating,
                          cardColor: cardColor,
                          borderColor: borderColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _AgentCard(
                    color: cardColor,
                    borderColor: borderColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Latest placement',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            _AgentStatusPill(status: 'Successful'),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '${_latestPlacement.tenant} · Unit ${_latestPlacement.unit}',
                          style: TextStyle(
                            fontSize: 14,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          '${_latestPlacement.property} · ${_formatNaira(_latestPlacement.annualRent)} annual rent',
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Divider(height: 1, color: borderColor),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '${_formatNaira(_latestPlacement.commission)} commission recorded',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.greenBackground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Open vacancies',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        '${_vacantUnits.length} available',
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (var i = 0; i < _vacantUnits.length; i++) ...[
                    _VacantUnitCard(
                      unit: _vacantUnits[i],
                      cardColor: cardColor,
                      borderColor: borderColor,
                    ),
                    if (i < _vacantUnits.length - 1)
                      const SizedBox(height: AppSpacing.sm),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: onBrowseVacancies,
                      icon: const Icon(Icons.search_rounded, size: 18),
                      label: const Text('Browse vacancies'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.greenBackground,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgentCard extends StatelessWidget {
  const _AgentCard({
    required this.child,
    required this.color,
    required this.borderColor,
  });

  final Widget child;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _AgentStatCard extends StatelessWidget {
  const _AgentStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.cardColor,
    required this.borderColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color cardColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return _AgentCard(
      color: cardColor,
      borderColor: borderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: AppColors.greenBackground,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _VacantUnitCard extends StatelessWidget {
  const _VacantUnitCard({
    required this.unit,
    required this.cardColor,
    required this.borderColor,
  });

  final _VacantUnit unit;
  final Color cardColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return _AgentCard(
      color: cardColor,
      borderColor: borderColor,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${unit.property} · ${unit.id}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '${unit.type} · ${_formatNaira(unit.rent)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _AgentStatusPill(status: unit.status, isWarning: true),
        ],
      ),
    );
  }
}

class _AgentStatusPill extends StatelessWidget {
  const _AgentStatusPill({
    required this.status,
    this.isWarning = false,
  });

  final String status;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final background = isWarning
        ? AppColors.tertiary.withValues(alpha: 0.14)
        : AppColors.greenBackground.withValues(alpha: 0.14);
    final foreground = isWarning ? AppColors.tertiary : AppColors.greenTextDeep;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

class _PlacementSummary {
  const _PlacementSummary({
    required this.tenant,
    required this.unit,
    required this.property,
    required this.annualRent,
    required this.commission,
  });

  final String tenant;
  final String unit;
  final String property;
  final int annualRent;
  final int commission;
}

class _VacantUnit {
  const _VacantUnit({
    required this.id,
    required this.property,
    required this.type,
    required this.rent,
    required this.status,
  });

  final String id;
  final String property;
  final String type;
  final int rent;
  final String status;
}

String _greetingForTime(DateTime time) {
  final hour = time.hour;
  if (hour < 12) return 'Good Morning';
  if (hour < 17) return 'Good Afternoon';
  return 'Good Evening';
}

String _formatNaira(int amount) {
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final reverseIndex = digits.length - i;
    if (i > 0 && reverseIndex % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  final prefix = amount < 0 ? '-₦' : '₦';
  return '$prefix$buffer';
}

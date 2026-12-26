import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../shared/extensions/context_extensions.dart';

/// Agent Verified Vacancies tab with live search and renter introduction action.
class VacanciesPage extends StatefulWidget {
  const VacanciesPage({
    this.onBack,
    super.key,
  });

  final VoidCallback? onBack;

  @override
  State<VacanciesPage> createState() => _VacanciesPageState();
}

class _VacanciesPageState extends State<VacanciesPage> {
  static const _propertyName = 'Palmview Apartments';
  static const _propertyAddress = '14 Admiralty Way, Lekki Phase 1, Lagos';

  static const _units = <_VerifiedVacancy>[
    _VerifiedVacancy(
      id: 'B204',
      propertyName: _propertyName,
      address: _propertyAddress,
      type: '2 Bedroom Flat',
      rent: 1200000,
    ),
    _VerifiedVacancy(
      id: 'C102',
      propertyName: _propertyName,
      address: _propertyAddress,
      type: '1 Bedroom Studio',
      rent: 850000,
    ),
  ];

  final _searchController = TextEditingController();
  String _query = '';

  List<_VerifiedVacancy> get _filteredUnits {
    final normalized = _query.trim().toLowerCase();
    if (normalized.isEmpty) return _units;
    return _units
        .where(
          (unit) => '${unit.id} ${unit.type}'.toLowerCase().contains(
            normalized,
          ),
        )
        .toList();
  }

  void _showIntroductionStarted(String unitId) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Introduction started for Unit $unitId.')),
      );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;
    final colorScheme = context.colorScheme;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final mutedFill = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final vacant = _filteredUnits;
    final countLabel =
        '${vacant.length} verified ${vacant.length == 1 ? 'home' : 'homes'} available';

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          _VacanciesTopBar(
            showBack: widget.onBack != null,
            onBack: widget.onBack,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                20,
                AppSpacing.xs,
                20,
                AppSpacing.lg,
              ),
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search unit or type',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 14,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(
                        color: AppColors.greenBackground,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  countLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (vacant.isEmpty)
                  _EmptyVacanciesCard(
                    cardColor: cardColor,
                    borderColor: borderColor,
                  )
                else
                  for (var i = 0; i < vacant.length; i++) ...[
                    _VacancyCard(
                      vacancy: vacant[i],
                      cardColor: cardColor,
                      borderColor: borderColor,
                      mutedFill: mutedFill,
                      onIntroduce: () => _showIntroductionStarted(vacant[i].id),
                    ),
                    if (i < vacant.length - 1)
                      const SizedBox(height: AppSpacing.md),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VacanciesTopBar extends StatelessWidget {
  const _VacanciesTopBar({
    required this.showBack,
    required this.onBack,
  });

  final bool showBack;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (showBack)
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
            Text(
              'Verified vacancies',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VacancyCard extends StatelessWidget {
  const _VacancyCard({
    required this.vacancy,
    required this.cardColor,
    required this.borderColor,
    required this.mutedFill,
    required this.onIntroduce,
  });

  final _VerifiedVacancy vacancy;
  final Color cardColor;
  final Color borderColor;
  final Color mutedFill;
  final VoidCallback onIntroduce;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cardColor,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${vacancy.propertyName} · ${vacancy.id}',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            vacancy.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.greenBackground.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
                child: const Text(
                  'Verified',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.greenTextDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: mutedFill,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vacancy.type,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: _formatNaira(vacancy.rent),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      TextSpan(
                        text: ' / year',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 44,
            child: FilledButton(
              onPressed: onIntroduce,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.greenBackground,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Introduce a renter'),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyVacanciesCard extends StatelessWidget {
  const _EmptyVacanciesCard({
    required this.cardColor,
    required this.borderColor,
  });

  final Color cardColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Text(
            'No matching vacancies',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Try a different unit or property type.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerifiedVacancy {
  const _VerifiedVacancy({
    required this.id,
    required this.propertyName,
    required this.address,
    required this.type,
    required this.rent,
  });

  final String id;
  final String propertyName;
  final String address;
  final String type;
  final int rent;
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

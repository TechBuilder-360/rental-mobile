import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../shared/extensions/context_extensions.dart';

/// Builds the main tenant Home tab page.
Widget home() => const HomePage();

/// Tenant rent savings dashboard displaying progress, tenancy details, and recent activity.
class HomePage extends StatefulWidget {
  const HomePage({
    this.onNotificationsTap,
    this.onApproveTransfer,
    this.now,
    super.key,
  });

  final VoidCallback? onNotificationsTap;
  final VoidCallback? onApproveTransfer;

  /// Optional timestamp override for testing time-of-day greetings.
  final DateTime? now;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _tenancy = _TenancySummary(
    tenant: 'Ada Okafor',
    rent: 1200000,
    monthsLeft: 4,
    property: 'Palmview Apartments',
    building: 'Block B',
    unit: '4C',
    start: 'Jan 2026',
    expiry: 'Dec 2026',
    landlord: 'Chinedu Eze',
  );

  int _saved = 900000;

  final List<_SavingsTransaction> _transactions = [
    const _SavingsTransaction(
      id: 'TXN834912',
      label: 'Rent savings deposit',
      date: '12 Dec 2026',
      amount: 100000,
      status: 'Completed',
    ),
    const _SavingsTransaction(
      id: 'TXN831204',
      label: 'Auto-save monthly top-up',
      date: '01 Dec 2026',
      amount: 150000,
      status: 'Completed',
    ),
    const _SavingsTransaction(
      id: 'TXN827550',
      label: 'Rent savings deposit',
      date: '18 Nov 2026',
      amount: 75000,
      status: 'Completed',
    ),
  ];

  int get _target => _tenancy.rent;
  int get _remaining => (_target - _saved).clamp(0, _target);
  int get _percent => ((_saved / _target) * 100).round().clamp(0, 100);
  bool get _reached => _saved >= _target;

  _SavingsSuggestion get _suggestion {
    final months = _tenancy.monthsLeft > 0 ? _tenancy.monthsLeft : 1;
    final monthly = (_remaining / months).ceil();
    final weekly = (_remaining / (months * 4)).ceil();
    return _SavingsSuggestion(monthly: monthly, weekly: weekly);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _handleNotificationsTap() {
    if (widget.onNotificationsTap != null) {
      widget.onNotificationsTap!();
      return;
    }
    _showSnackBar('No new notifications.');
  }

  void _handleApproveTransfer() {
    if (widget.onApproveTransfer != null) {
      widget.onApproveTransfer!();
      return;
    }
    _showSnackBar('Transfer approval screen coming soon.');
  }

  Future<void> _openDepositSheet() async {
    final tip = _suggestion;
    final quickAmounts = <int>{25000, 50000, if (tip.monthly > 0) tip.monthly}
        .toList();

    final depositedAmount = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _DepositBottomSheet(
        initialAmount: '50000',
        quickAmounts: quickAmounts,
      ),
    );

    if (depositedAmount == null || depositedAmount <= 0 || !mounted) return;

    final refCode = 'TXN${830000 + (depositedAmount % 9999)}';
    setState(() {
      _saved += depositedAmount;
      _transactions.insert(
        0,
        _SavingsTransaction(
          id: refCode,
          label: 'Rent savings deposit',
          date: 'Just now',
          amount: depositedAmount,
          status: 'Completed',
        ),
      );
    });

    _showSnackBar('${_formatNaira(depositedAmount)} added · Ref $refCode');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;
    final colorScheme = context.colorScheme;
    final topInset = MediaQuery.paddingOf(context).top;
    final tip = _suggestion;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final mutedFill = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: SingleChildScrollView(
        child: Stack(
          children: [
            _HeroHeader(
              greeting: _greetingForTime(widget.now ?? DateTime.now()),
              tenantName: _tenancy.tenant,
              topInset: topInset,
              onNotificationsTap: _handleNotificationsTap,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                topInset + 96,
                20,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DashboardCard(
                    color: cardColor,
                    borderColor: borderColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'RENT SAVINGS',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '$_percent%',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.greenBackground,
                              ),
                            ),
                          ],
                        ),
                        if (_reached) ...[
                          const SizedBox(height: AppSpacing.md),
                          const Row(
                            children: [
                              Icon(
                                Icons.celebration_rounded,
                                size: 20,
                                color: AppColors.greenTextDeep,
                              ),
                              SizedBox(width: AppSpacing.xs),
                              Text(
                                'Rent target reached',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.greenTextDeep,
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _formatNaira(_saved),
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                            height: 1.15,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'of ${_formatNaira(_target)} target',
                          style: TextStyle(
                            fontSize: 14,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusFull,
                          ),
                          child: LinearProgressIndicator(
                            value: _percent / 100,
                            minHeight: 10,
                            color: AppColors.greenBackground,
                            backgroundColor: AppColors.greenBackground
                                .withValues(alpha: 0.16),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: _MetricTile(
                                label: 'Remaining',
                                value: _formatNaira(_remaining),
                                backgroundColor: mutedFill,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _MetricTile(
                                label: 'Rent due in',
                                value: '${_tenancy.monthsLeft} months',
                                backgroundColor: mutedFill,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton.icon(
                            onPressed: _reached
                                ? _handleApproveTransfer
                                : _openDepositSheet,
                            icon: _reached
                                ? const SizedBox.shrink()
                                : const Icon(Icons.add_rounded, size: 18),
                            label: Text(
                              _reached
                                  ? 'Approve transfer to landlord'
                                  : 'Add to rent savings',
                            ),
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
                  if (!_reached) ...[
                    const SizedBox(height: AppSpacing.md),
                    _DashboardCard(
                      color: isDark
                          ? AppColors.greenTextDeep.withValues(alpha: 0.25)
                          : const Color(0xFFECFDF5),
                      borderColor: isDark
                          ? AppColors.greenBackground.withValues(alpha: 0.35)
                          : const Color(0xFFA7F3D0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Suggested savings',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? const Color(0xFFA7F3D0)
                                  : AppColors.greenTextDeep,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.md,
                            runSpacing: AppSpacing.xxs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: _formatNaira(tip.monthly),
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' /month',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: _formatNaira(tip.weekly),
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' /week',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  _DashboardCard(
                    color: cardColor,
                    borderColor: borderColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'My tenancy',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            _StatusPill(status: 'Active'),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '${_tenancy.property} · ${_tenancy.building} · Unit ${_tenancy.unit}',
                          style: TextStyle(
                            fontSize: 14,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 15,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              '${_tenancy.start} – ${_tenancy.expiry}',
                              style: TextStyle(
                                fontSize: 12,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Divider(height: 1, color: borderColor),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Landlord: ${_tenancy.landlord}',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => _showSnackBar(
                                'Thanks! Your rating was submitted.',
                              ),
                              icon: const Icon(
                                Icons.star_outline_rounded,
                                size: 16,
                              ),
                              label: const Text('Rate'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.greenBackground,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.xs,
                                  vertical: AppSpacing.xxs,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                textStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: AppSpacing.xxs,
                      bottom: AppSpacing.xs,
                    ),
                    child: Text(
                      'Recent activity',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  _DashboardCard(
                    color: cardColor,
                    borderColor: borderColor,
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < _transactions.length; i++) ...[
                          _TransactionRow(transaction: _transactions[i]),
                          if (i < _transactions.length - 1)
                            Divider(height: 1, color: borderColor),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Center(
                    child: TextButton(
                      onPressed: () => setState(() => _saved = _target),
                      style: TextButton.styleFrom(
                        foregroundColor: colorScheme.onSurfaceVariant,
                      ),
                      child: Text(
                        'Preview: jump to target reached',
                        style: TextStyle(
                          fontSize: 12,
                          decoration: TextDecoration.underline,
                          color: colorScheme.onSurfaceVariant,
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

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.greeting,
    required this.tenantName,
    required this.topInset,
    required this.onNotificationsTap,
  });

  final String greeting;
  final String tenantName;
  final double topInset;
  final VoidCallback onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topInset + 20, 20, 96),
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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tenantName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Semantics(
            label: 'Notifications',
            button: true,
            child: InkWell(
              onTap: onNotificationsTap,
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: SizedBox(
                        width: 8,
                        height: 8,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.warning,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({
    required this.child,
    required this.color,
    required this.borderColor,
    this.padding = const EdgeInsets.all(AppSpacing.md),
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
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

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.backgroundColor,
  });

  final String label;
  final String value;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.greenBackground.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      child: Text(
        status,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.greenTextDeep,
        ),
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.transaction});

  final _SavingsTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${transaction.id} · ${transaction.date}',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatNaira(transaction.amount),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              _StatusPill(status: transaction.status),
            ],
          ),
        ],
      ),
    );
  }
}

class _DepositBottomSheet extends StatefulWidget {
  const _DepositBottomSheet({
    required this.initialAmount,
    required this.quickAmounts,
  });

  final String initialAmount;
  final List<int> quickAmounts;

  @override
  State<_DepositBottomSheet> createState() => _DepositBottomSheetState();
}

class _DepositBottomSheetState extends State<_DepositBottomSheet> {
  late final TextEditingController _amountController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: widget.initialAmount)
      ..addListener(_handleChange);
  }

  void _handleChange() {
    if (mounted) setState(() {});
  }

  int get _parsedAmount => int.tryParse(_amountController.text) ?? 0;

  @override
  void dispose() {
    _amountController
      ..removeListener(_handleChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final amount = _parsedAmount;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        bottomInset + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Add to rent savings',
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Paid securely through our payment partner.',
            style: context.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              prefixText: '₦ ',
              prefixStyle: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurfaceVariant,
              ),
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
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final preset in widget.quickAmounts)
                OutlinedButton(
                  onPressed: () {
                    final text = '$preset';
                    _amountController.value = TextEditingValue(
                      text: text,
                      selection: TextSelection.collapsed(offset: text.length),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusFull,
                      ),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(_formatNaira(preset)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: amount > 0
                  ? () => Navigator.of(context).pop(amount)
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.greenBackground,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.greenBackground.withValues(
                  alpha: 0.45,
                ),
                disabledForegroundColor: Colors.white.withValues(alpha: 0.85),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(
                amount > 0 ? 'Deposit ${_formatNaira(amount)}' : 'Deposit',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TenancySummary {
  const _TenancySummary({
    required this.tenant,
    required this.rent,
    required this.monthsLeft,
    required this.property,
    required this.building,
    required this.unit,
    required this.start,
    required this.expiry,
    required this.landlord,
  });

  final String tenant;
  final int rent;
  final int monthsLeft;
  final String property;
  final String building;
  final String unit;
  final String start;
  final String expiry;
  final String landlord;
}

class _SavingsSuggestion {
  const _SavingsSuggestion({
    required this.monthly,
    required this.weekly,
  });

  final int monthly;
  final int weekly;
}

class _SavingsTransaction {
  const _SavingsTransaction({
    required this.id,
    required this.label,
    required this.date,
    required this.amount,
    required this.status,
  });

  final String id;
  final String label;
  final String date;
  final int amount;
  final String status;
}

String _greetingForTime(DateTime time) {
  final hour = time.hour;
  if (hour < 12) return 'Good Morning,';
  if (hour < 17) return 'Good Afternoon,';
  return 'Good Evening,';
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

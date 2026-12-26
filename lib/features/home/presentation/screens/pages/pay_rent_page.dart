import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../shared/extensions/context_extensions.dart';

enum _TransferStep { review, auth, done }

/// Tenant "Pay rent" screen covering transfer review, PIN/biometric authorization, and confirmation.
class PayRentPage extends StatefulWidget {
  const PayRentPage({
    this.onCancel,
    this.onStartNewGoal,
    super.key,
  });

  final VoidCallback? onCancel;
  final VoidCallback? onStartNewGoal;

  @override
  State<PayRentPage> createState() => _PayRentPageState();
}

class _PayRentPageState extends State<PayRentPage> {
  static const _landlord = 'Chinedu Eze';
  static const _property = 'Palmview Apartments';
  static const _building = 'Block B';
  static const _unit = '4C';
  static const _account = 'GTBank ·••• 4821';
  static const _rent = 1200000;
  static const _commissionPct = 10;

  _TransferStep _step = _TransferStep.review;
  String _pin = '';

  int get _fee => (_rent * 0.01).round();
  int get _landlordNet => _rent - _fee;
  int get _commission => (_rent * _commissionPct / 100).round();
  int get _tenantTotal => _rent + _commission;

  void _handleBack() {
    if (_step == _TransferStep.auth) {
      setState(() {
        _step = _TransferStep.review;
        _pin = '';
      });
      return;
    }
    widget.onCancel?.call();
  }

  void _handleStartNewGoal() {
    setState(() {
      _step = _TransferStep.review;
      _pin = '';
    });
    widget.onStartNewGoal?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;
    final colorScheme = context.colorScheme;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    if (_step == _TransferStep.done) {
      return _buildDoneView(
        colorScheme: colorScheme,
        cardColor: cardColor,
        borderColor: borderColor,
      );
    }

    final title = _step == _TransferStep.review
        ? 'Confirm rent transfer'
        : 'Authorize payment';

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          _PayRentTopBar(
            title: title,
            showBack: _step == _TransferStep.auth || widget.onCancel != null,
            onBack: _handleBack,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20,
                        AppSpacing.xs,
                        20,
                        AppSpacing.lg,
                      ),
                      child: _step == _TransferStep.review
                          ? _buildReviewStep(
                              isDark: isDark,
                              colorScheme: colorScheme,
                              cardColor: cardColor,
                              borderColor: borderColor,
                            )
                          : _buildAuthStep(
                              isDark: isDark,
                              colorScheme: colorScheme,
                              cardColor: cardColor,
                              borderColor: borderColor,
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep({
    required bool isDark,
    required ColorScheme colorScheme,
    required Color cardColor,
    required Color borderColor,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SurfaceCard(
              color: cardColor,
              borderColor: borderColor,
              child: const Column(
                children: [
                  _SummaryRow(label: 'Landlord', value: _landlord),
                  _SummaryRow(label: 'Property', value: _property),
                  _SummaryRow(label: 'Building', value: _building),
                  _SummaryRow(label: 'Unit', value: _unit),
                  _SummaryRow(label: 'Landlord account', value: _account),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _SurfaceCard(
              color: cardColor,
              borderColor: borderColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                    child: Text(
                      'PAYMENT BREAKDOWN',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  _SummaryRow(label: 'Rent', value: _formatNaira(_rent)),
                  _SummaryRow(
                    label: 'Platform fee (1%)',
                    value: '− ${_formatNaira(_fee)}',
                  ),
                  _SummaryRow(
                    label: 'Landlord receives',
                    value: _formatNaira(_landlordNet),
                  ),
                  _SummaryRow(
                    label: 'Agent commission ($_commissionPct%)',
                    value: _formatNaira(_commission),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Divider(height: 1, color: borderColor),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: _SummaryRow(
                      label: 'Total you pay',
                      value: _formatNaira(_tenantTotal),
                      isStrong: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.greenTextDeep.withValues(alpha: 0.25)
                          : const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                    ),
                    child: Text(
                      "The agent commission is charged to you separately and is not taken from your landlord's rent.",
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: isDark
                            ? const Color(0xFFA7F3D0)
                            : AppColors.greenTextDeep,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: widget.onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colorScheme.onSurface,
                      side: BorderSide(color: borderColor),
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
                    child: const Text('Cancel'),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: () => setState(() {
                      _step = _TransferStep.auth;
                      _pin = '';
                    }),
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
                    child: const Text('Yes, approve'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAuthStep({
    required bool isDark,
    required ColorScheme colorScheme,
    required Color cardColor,
    required Color borderColor,
  }) {
    final canAuthorize = _pin.length >= 4;

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          children: [
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.greenTextDeep.withValues(alpha: 0.3)
                    : const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.verified_user_outlined,
                size: 32,
                color: AppColors.greenBackground,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Enter your transaction PIN',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Authorizing ${_formatNaira(_tenantTotal)} total',
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _TransactionPinInput(
              value: _pin,
              onChanged: (value) => setState(() => _pin = value),
              cardColor: cardColor,
              borderColor: borderColor,
              textColor: colorScheme.onSurface,
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton.icon(
              onPressed: () => setState(() => _step = _TransferStep.done),
              icon: const Icon(Icons.fingerprint_rounded, size: 20),
              label: const Text('Use biometrics'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.greenBackground,
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xl),
          child: SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: canAuthorize
                  ? () => setState(() => _step = _TransferStep.done)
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
              child: const Text('Authorize payment'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDoneView({
    required ColorScheme colorScheme,
    required Color cardColor,
    required Color borderColor,
  }) {
    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.lg,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.greenBackground.withValues(
                          alpha: 0.15,
                        ),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.check_circle_outline_rounded,
                        size: 42,
                        color: AppColors.greenBackground,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Rent paid',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Your rent payment of ${_formatNaira(_rent)} was successfully approved. $_landlord received ${_formatNaira(_landlordNet)}.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Transaction TXN829374',
                      style: TextStyle(
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _SurfaceCard(
                      color: cardColor,
                      borderColor: borderColor,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Start your next rent savings goal?',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            "We'll set a new ${_formatNaira(_rent)} target for the next rent cycle.",
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: FilledButton(
                              onPressed: _handleStartNewGoal,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.greenBackground,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              child: const Text('Yes, start new goal'),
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
    );
  }
}

class _PayRentTopBar extends StatelessWidget {
  const _PayRentTopBar({
    required this.title,
    required this.showBack,
    required this.onBack,
  });

  final String title;
  final bool showBack;
  final VoidCallback onBack;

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
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({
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
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isStrong = false,
  });

  final String label;
  final String value;
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isStrong ? FontWeight.w700 : FontWeight.w500,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionPinInput extends StatefulWidget {
  const _TransactionPinInput({
    required this.value,
    required this.onChanged,
    required this.cardColor,
    required this.borderColor,
    required this.textColor,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final Color cardColor;
  final Color borderColor;
  final Color textColor;

  @override
  State<_TransactionPinInput> createState() => _TransactionPinInputState();
}

class _TransactionPinInputState extends State<_TransactionPinInput> {
  static const _pinLength = 4;

  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant _TransactionPinInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  void _handleFocusChange() {
    if (mounted) setState(() {});
  }

  void _handleChanged(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final clipped = digits.length > _pinLength
        ? digits.substring(0, _pinLength)
        : digits;

    if (clipped != _controller.text) {
      _controller.value = TextEditingValue(
        text: clipped,
        selection: TextSelection.collapsed(offset: clipped.length),
      );
    }

    widget.onChanged(clipped);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pin = _controller.text;
    final activeIndex = pin.length.clamp(0, _pinLength - 1);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _focusNode.requestFocus,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: 0,
            child: SizedBox(
              width: 260,
              height: 56,
              child: Semantics(
                label: 'Transaction PIN',
                textField: true,
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  maxLength: _pinLength,
                  enableInteractiveSelection: false,
                  showCursor: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(_pinLength),
                  ],
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    counterText: '',
                  ),
                  onChanged: _handleChanged,
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < _pinLength; i++) ...[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: widget.cardColor,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(
                        color: _focusNode.hasFocus && i == activeIndex
                            ? AppColors.greenBackground
                            : i < pin.length
                            ? AppColors.greenBackground.withValues(alpha: 0.6)
                            : widget.borderColor,
                        width: _focusNode.hasFocus && i == activeIndex
                            ? 1.8
                            : 1,
                      ),
                    ),
                    child: Text(
                      i < pin.length ? '•' : '',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: widget.textColor,
                      ),
                    ),
                  ),
                  if (i < _pinLength - 1) const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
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

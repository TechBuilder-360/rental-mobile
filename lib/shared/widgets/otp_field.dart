import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../extensions/context_extensions.dart';

/// Reusable 6-digit one-time passcode input with visual digit cells.
///
/// Backed by a single [TextField] so paste, backspace, and platform OTP
/// autofill work reliably across iOS and Android.
class OtpField extends StatefulWidget {
  const OtpField({
    required this.label,
    required this.target,
    required this.value,
    required this.onChanged,
    this.length = 6,
    this.onCompleted,
    this.onResend,
    super.key,
  });

  final String label;
  final String target;
  final String value;
  final ValueChanged<String> onChanged;
  final int length;
  final ValueChanged<String>? onCompleted;
  final VoidCallback? onResend;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant OtpField oldWidget) {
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

  void _handleTextChanged(String raw) {
    final digitsOnly = raw.replaceAll(RegExp(r'\D'), '');
    final clipped = digitsOnly.length > widget.length
        ? digitsOnly.substring(0, widget.length)
        : digitsOnly;

    if (clipped != _controller.text) {
      _controller.value = TextEditingValue(
        text: clipped,
        selection: TextSelection.collapsed(offset: clipped.length),
      );
    }

    widget.onChanged(clipped);
    if (clipped.length == widget.length) {
      widget.onCompleted?.call(clipped);
    }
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
    final colorScheme = context.colorScheme;
    final isDark = context.theme.brightness == Brightness.dark;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final code = _controller.text;
    final activeIndex = code.length.clamp(0, widget.length - 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: context.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text.rich(
          TextSpan(
            text: 'We sent a ${widget.length}-digit code to ',
            style: context.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            children: [
              TextSpan(
                text: widget.target,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const TextSpan(text: '.'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _focusNode.requestFocus,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Hidden single input handles keyboard, paste, backspace, and autofill.
              Opacity(
                opacity: 0,
                child: SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    maxLength: widget.length,
                    enableInteractiveSelection: false,
                    showCursor: false,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
                    ],
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      counterText: '',
                    ),
                    onChanged: _handleTextChanged,
                  ),
                ),
              ),
              IgnorePointer(
                child: Row(
                  children: [
                    for (var i = 0; i < widget.length; i++) ...[
                      Expanded(
                        child: _OtpDigitBox(
                          digit: i < code.length ? code[i] : '',
                          isFocused: _focusNode.hasFocus && i == activeIndex,
                          isFilled: i < code.length,
                          cardColor: cardColor,
                          borderColor: borderColor,
                          textColor: colorScheme.onSurface,
                        ),
                      ),
                      if (i < widget.length - 1)
                        const SizedBox(width: AppSpacing.xs),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (widget.onResend != null) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text(
                "Didn't receive a code? ",
                style: context.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              GestureDetector(
                onTap: widget.onResend,
                child: const Text(
                  'Resend',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.greenBackgroundDeep,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _OtpDigitBox extends StatelessWidget {
  const _OtpDigitBox({
    required this.digit,
    required this.isFocused,
    required this.isFilled,
    required this.cardColor,
    required this.borderColor,
    required this.textColor,
  });

  final String digit;
  final bool isFocused;
  final bool isFilled;
  final Color cardColor;
  final Color borderColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final effectiveBorderColor = isFocused
        ? AppColors.greenBackground
        : isFilled
        ? AppColors.greenBackground.withValues(alpha: 0.6)
        : borderColor;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: effectiveBorderColor,
          width: isFocused ? 1.8 : 1,
        ),
      ),
      child: Text(
        digit,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

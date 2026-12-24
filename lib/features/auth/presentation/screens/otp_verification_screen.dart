import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/otp_field.dart';

/// Indicates whether the OTP verification screen was launched from login or registration.
enum OtpVerificationFlow { login, register }

/// Dedicated 6-digit email OTP verification screen used by login and registration flows.
class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    required this.email,
    this.flow = OtpVerificationFlow.register,
    this.onVerified,
    super.key,
  });

  final String email;
  final OtpVerificationFlow flow;

  /// Optional callback invoked after submitting a valid 6-digit OTP code.
  /// When omitted, navigates to [RoutePaths.home].
  final VoidCallback? onVerified;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  String _code = '';

  bool get _isLoginFlow => widget.flow == OtpVerificationFlow.login;

  void _handleSubmit() {
    if (_code.length < 6) return;

    final message = _isLoginFlow
        ? "Signed in. We've sent a login notification to your email."
        : 'Email verified. Your Santa account is ready.';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

    if (widget.onVerified != null) {
      widget.onVerified!();
      return;
    }

    context.go(RoutePaths.home);
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.onboarding);
    }
  }

  void _handleResendCode() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('A new code was sent to ${widget.email}.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = _code.length >= 6;
    final title = _isLoginFlow ? 'Log in' : 'Verify email';
    final submitLabel = _isLoginFlow ? 'Log in' : 'Verify & continue';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: _handleBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(title),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppLogo(
                            size: 48,
                            backgroundColor: AppColors.greenBackground,
                            iconColor: Colors.white,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          OtpField(
                            label: 'Enter your email code',
                            target: widget.email,
                            value: _code,
                            onChanged: (value) => setState(() => _code = value),
                            onResend: _handleResendCode,
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xl),
                        child: SizedBox(
                          height: 52,
                          child: FilledButton(
                            onPressed: canSubmit ? _handleSubmit : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.greenBackground,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: AppColors.greenBackground
                                  .withValues(alpha: 0.45),
                              disabledForegroundColor: Colors.white.withValues(
                                alpha: 0.85,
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
                            child: Text(submitLabel),
                          ),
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
    );
  }
}

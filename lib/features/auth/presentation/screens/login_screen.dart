import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/extensions/context_extensions.dart';
import '../../../../shared/widgets/app_logo.dart';
import 'otp_verification_screen.dart';

/// Passwordless login screen requesting the user's email before navigating to OTP verification.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    this.onSendCode,
    super.key,
  });

  /// Optional callback invoked with the normalized email when sending a login code.
  /// When omitted, pushes [RoutePaths.verify] with the email and login flow.
  final void Function(String email)? onSendCode;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _hasAttemptedEmailSubmit = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_handleEmailInputChanged);
  }

  void _handleEmailInputChanged() {
    if (mounted) setState(() {});
  }

  String? _validateEmail(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return 'Enter your email address.';
    }
    if (trimmed.length > 255 || !_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  void _sendCode() {
    setState(() => _hasAttemptedEmailSubmit = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final normalizedEmail = _emailController.text.trim().toLowerCase();
    _emailController.text = normalizedEmail;

    if (widget.onSendCode != null) {
      widget.onSendCode!(normalizedEmail);
      return;
    }

    final uri = Uri(
      path: RoutePaths.verify,
      queryParameters: {
        'email': normalizedEmail,
        'flow': OtpVerificationFlow.login.name,
      },
    );
    context.push(uri.toString());
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.onboarding);
    }
  }

  @override
  void dispose() {
    _emailController
      ..removeListener(_handleEmailInputChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final canSendCode = _emailController.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: _handleBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Log in'),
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
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _hasAttemptedEmailSubmit
                        ? AutovalidateMode.onUserInteraction
                        : AutovalidateMode.disabled,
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
                            Text(
                              'Welcome back',
                              style: context.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              "Enter your email. We'll send a one-time code.",
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              'Email address',
                              style: context.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              textInputAction: TextInputAction.done,
                              autocorrect: false,
                              maxLength: 255,
                              validator: _validateEmail,
                              onFieldSubmitted: (_) => _sendCode(),
                              decoration: InputDecoration(
                                hintText: 'ada@example.com',
                                counterText: '',
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: 14,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                  borderSide: const BorderSide(
                                    color: AppColors.greenBackground,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xl),
                          child: SizedBox(
                            height: 52,
                            child: FilledButton(
                              onPressed: canSendCode ? _sendCode : null,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.greenBackground,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: AppColors
                                    .greenBackground
                                    .withValues(alpha: 0.45),
                                disabledForegroundColor: Colors.white
                                    .withValues(alpha: 0.85),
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
                              child: const Text('Send code'),
                            ),
                          ),
                        ),
                      ],
                    ),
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

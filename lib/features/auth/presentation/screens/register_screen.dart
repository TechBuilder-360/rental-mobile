import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/extensions/context_extensions.dart';
import 'otp_verification_screen.dart';

/// Registration screen collecting first name, last name, and email address.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    this.onContinue,
    super.key,
  });

  /// Optional callback invoked with the normalized email when registration input is valid.
  final void Function(String email)? onContinue;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();

  String? _formError;

  @override
  void initState() {
    super.initState();
    _firstNameController.addListener(_clearErrorOnEdit);
    _lastNameController.addListener(_clearErrorOnEdit);
    _emailController.addListener(_clearErrorOnEdit);
  }

  void _clearErrorOnEdit() {
    if (_formError != null && mounted) {
      setState(() => _formError = null);
    }
  }

  void _handleSubmit() {
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim().toLowerCase();

    final isValid =
        firstName.isNotEmpty &&
        firstName.length <= 100 &&
        lastName.isNotEmpty &&
        lastName.length <= 100 &&
        email.isNotEmpty &&
        email.length <= 255 &&
        _emailRegex.hasMatch(email);

    if (!isValid) {
      setState(() {
        _formError =
            'Enter your first name, last name, and a valid email address.';
      });
      return;
    }

    setState(() => _formError = null);

    if (widget.onContinue != null) {
      widget.onContinue!(email);
      return;
    }

    final uri = Uri(
      path: RoutePaths.verify,
      queryParameters: {
        'email': email,
        'flow': OtpVerificationFlow.register.name,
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

  InputDecoration _fieldDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      counterText: '',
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
    );
  }

  @override
  void dispose() {
    _firstNameController
      ..removeListener(_clearErrorOnEdit)
      ..dispose();
    _lastNameController
      ..removeListener(_clearErrorOnEdit)
      ..dispose();
    _emailController
      ..removeListener(_clearErrorOnEdit)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final labelStyle = context.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w500,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: _handleBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Create account'),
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
                          Text(
                            'Create your account',
                            style: context.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Everyone starts with one Santa account.',
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text('First name', style: labelStyle),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _firstNameController,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.givenName],
                            textInputAction: TextInputAction.next,
                            maxLength: 100,
                            decoration: _fieldDecoration('Ada'),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text('Last name', style: labelStyle),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _lastNameController,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.familyName],
                            textInputAction: TextInputAction.next,
                            maxLength: 100,
                            decoration: _fieldDecoration('Okafor'),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text('Email address', style: labelStyle),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            textInputAction: TextInputAction.done,
                            autocorrect: false,
                            maxLength: 255,
                            onSubmitted: (_) => _handleSubmit(),
                            decoration: _fieldDecoration('ada@example.com'),
                          ),
                          if (_formError != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                _formError!,
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.error,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                            ),
                            child: Text(
                              "We'll send a one-time code to your email to confirm it's you.",
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                height: 1.4,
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
                            onPressed: _handleSubmit,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.greenBackground,
                              foregroundColor: Colors.white,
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
                            child: const Text('Continue'),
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

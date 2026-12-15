import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_toast.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

import '../widgets/auth_form_card.dart';
import '../widgets/auth_intro.dart';
import '../widgets/otp/otp_code_field.dart';
import '../widgets/otp/resend_code_row.dart';

class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({
    required this.emailAddress,
    required this.onResend,
    required this.onChangeAddress,
    required this.onBack,
    required this.onVerified,
    super.key,
  });

  final String emailAddress;

  final VoidCallback onResend;
  final VoidCallback onChangeAddress;
  final VoidCallback onBack;

  /// Called after successful verification.
  final VoidCallback onVerified;

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  String _code = '';

  void _submit() {
    if (_code.length != 6) {
      AppToast.error(
        context,
        message: "Code too short!",
        description: "Enter the complete 6-digit code.",
      );

      return;
    }

    context.read<AuthBloc>().add(
      VerifyEmailRequested(email: widget.emailAddress, otpCode: _code),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthEmailVerified) {
          AppToast.success(context, message: "Email verified successfully!");
          widget.onVerified();
        }

        if (state is VerifyEmailFailure) {
          AppToast.error(
            context,
            message: "Email verification failed!",
            description: state.message,
          );
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xl,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 48,
                  ),
                  child: IntrinsicHeight(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Header
                            _buildHeader(context),
                            const Spacer(),
                            // Intro
                            const AuthIntro(
                              eyebrow: 'TWO-STEP VERIFICATION',
                              title: 'Enter verification code',
                              description: '',
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            // Message
                            _buildMessage(context),
                            const SizedBox(height: AppSpacing.xl),
                            // OTP code form input
                            _buildCodeForm(context),
                            const Spacer(),
                            // Footer
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpacing.md,
                              ),
                              child: _buildFooter(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton.filledTonal(
          onPressed: widget.onBack,
          tooltip: 'Back to sign up',
          icon: const Icon(Icons.arrow_back),
        ),
        Text('Vesper', style: textTheme.headlineMedium),
        const SizedBox(width: 48),
      ],
    );
  }

  Widget _buildMessage(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Text.rich(
      TextSpan(
        style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        children: [
          const TextSpan(text: 'We sent a 6-digit code to '),
          TextSpan(
            text: widget.emailAddress,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const TextSpan(text: '. It expires in 10 minutes.'),
        ],
      ),
    );
  }

  Widget _buildCodeForm(BuildContext context) {
    return AuthFormCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('6-digit code', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.sm),

          OtpCodeField(
            onChanged: (value) {
              setState(() {
                _code = value;
              });
            },
          ),

          const SizedBox(height: AppSpacing.lg),

          ResendCodeRow(onResend: widget.onResend),

          const SizedBox(height: AppSpacing.lg),

          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              final isLoading = state is AuthLoading;

              return AppButton(
                label: 'Verify email',
                isLoading: isLoading,
                onPressed: isLoading ? null : _submit,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Wrong email?',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
        TextButton(
          onPressed: widget.onChangeAddress,
          child: const Text('Change address'),
        ),
      ],
    );
  }
}

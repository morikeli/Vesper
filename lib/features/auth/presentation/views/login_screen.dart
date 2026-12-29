import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vesper/core/constants/app_icons.dart';

import '../../../../core/utils/app_toast.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

import '../widgets/auth_footer.dart';
import '../widgets/auth_form_card.dart';
import '../widgets/auth_intro.dart';
import '../widgets/auth_page_layout.dart';
import '../widgets/password_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    required this.onUseOtp,
    required this.onCreateAccount,
    required this.onAuthenticated,
    super.key,
    this.onAppleSignIn,
    this.onGoogleSignIn,
  });

  final VoidCallback onUseOtp;
  final VoidCallback onCreateAccount;

  /// Called after successful authentication.
  final VoidCallback onAuthenticated;

  final VoidCallback? onAppleSignIn;
  final VoidCallback? onGoogleSignIn;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }

    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    context.read<AuthBloc>().add(
      LoginRequested(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AuthFormCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _emailController,
              prefixIcon: AppIcons.emailIcon,
              label: 'Email or phone',
              hintText: 'maya@vesper.film',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              validator: _required,
            ),

            const SizedBox(height: AppSpacing.lg),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Password',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                TextButton(
                  onPressed: widget.onUseOtp,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.primary,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Use OTP instead'),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.xs),

            PasswordField(
              controller: _passwordController,
              prefixIcon: AppIcons.passwordIcon,
              label: '',
              hintText: 'Enter your password',
              textInputAction: TextInputAction.done,
              validator: _required,
            ),

            const SizedBox(height: AppSpacing.lg),

            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                final isLoading = state is AuthLoading;

                return AppButton(
                  label: 'Sign in',
                  isLoading: isLoading,
                  onPressed: isLoading ? null : _submit,
                );
              },
            ),

            const SizedBox(height: AppSpacing.lg),

            const _AuthDivider(),

            const SizedBox(height: AppSpacing.md),

            _buildSocialButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButtons() {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: 'Apple',
            variant: AppButtonVariant.secondary,
            leading: const Icon(AppIcons.appleLogo),
            onPressed: widget.onAppleSignIn,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppButton(
            label: 'Google',
            variant: AppButtonVariant.secondary,
            leading: AppIcons.brandLogo(
              AppIcons.googleLogo,
              size: 18,
              semanticsLabel: 'Google logo',
            ),
            onPressed: widget.onGoogleSignIn,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is IsAuthenticated) {
          AppToast.success(context, message: state.response.message);
          widget.onAuthenticated();
        }

        if (state is LoginFailure) {
          AppToast.error(
            context,
            message: "Authentication failed!",
            description: state.message,
          );
        }
      },
      child: AuthPageLayout(
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthIntro(
              title: 'Welcome back to the screening room',
              description:
                  'Sign in to continue watching independent films and creator reels.',
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildForm(context),
          ],
        ),
        footer: AuthFooter(
          message: 'New to Vesper?',
          actionLabel: 'Create account',
          onAction: widget.onCreateAccount,
        ),
      ),
    );
  }
}

class _AuthDivider extends StatelessWidget {
  const _AuthDivider();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(child: Divider(color: colors.outlineVariant)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            'OR CONTINUE WITH',
            style: textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(child: Divider(color: colors.outlineVariant)),
      ],
    );
  }
}

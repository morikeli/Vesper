import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vesper/core/constants/app_icons.dart';

import '../../../../core/utils/app_toast.dart';
import '../../../../shared/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_dropdown_field.dart';
import '../../../../shared/widgets/app_text_field.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

import '../widgets/auth_footer.dart';
import '../widgets/auth_form_card.dart';
import '../widgets/auth_intro.dart';
import '../widgets/auth_page_layout.dart';
import '../widgets/password_field.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({
    required this.onSignIn,
    required this.onVerificationRequired,
    super.key,
  });

  final VoidCallback onSignIn;

  /// Called after successful signup so the app can navigate to OTP.
  final ValueChanged<String> onVerificationRequired;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _genderController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _acceptedTerms = false;

  static const List<String> _genderOptions = ["male", "female"];

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _genderController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required!';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Enter a password!";
    }

    if (value.length < 8) {
      return "Password must contain at least 8 characters!";
    }

    if (!RegExp(r"[A-Z]").hasMatch(value)) {
      return "Password must contain at least one uppercase letter!";
    }

    if (!RegExp(r"[a-z]").hasMatch(value)) {
      return "Password must contain at least one lowercase letter!";
    }

    if (!RegExp(r"[0-9]").hasMatch(value)) {
      return "Password must contain at least one number!";
    }

    if (!RegExp(
      r'''[\^$*.\[\]{}()?\"!@#%&/\\,><':;|_~`=+\-]''',
    ).hasMatch(value)) {
      return "Password must contain at least one special character!";
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Please confirm your password!";
    }

    if (value != _passwordController.text) {
      return "Passwords do not match!";
    }

    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (!_acceptedTerms) {
      AppToast.warning(
        context,
        message: "Please accept the terms and conditions to continue!",
      );

      return;
    }

    context.read<AuthBloc>().add(
      SignupRequested(
        name: _nameController.text.trim(),
        username: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        gender: _genderController.text,
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSignupSuccess) {
          AppToast.success(context, message: "Account created successfully!");
          widget.onVerificationRequired(state.username);
        }

        if (state is SignupFailure) {
          AppToast.error(
            context,
            message: "Signup failed!",
            description: state.message,
          );
        }
      },
      child: AuthPageLayout(
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.xl),
            const AuthIntro(
              title: 'Join the creator catalog',
              description:
                  'Stream full-length essays, upload 4K shorts, and follow independent directors.',
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildForm(context),
          ],
        ),
        footer: AuthFooter(
          message: 'Already have an account?',
          actionLabel: 'Sign in',
          onAction: widget.onSignIn,
        ),
      ),
    );
  }

  // Signup form
  Widget _buildForm(BuildContext context) {
    return AuthFormCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // User's fullname text field
            AppTextField(
              controller: _nameController,
              prefixIcon: AppIcons.fullNameIcon,
              label: 'Full name',
              hintText: 'Maya Lin',
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: _required,
            ),

            const SizedBox(height: AppSpacing.md),

            // Username text field
            AppTextField(
              controller: _usernameController,
              prefixIcon: AppIcons.usernameIcon,
              label: 'Username',
              hintText: 'mayalin.the.director',
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: _required,
            ),

            const SizedBox(height: AppSpacing.md),

            // Email address input field
            AppTextField(
              controller: _emailController,
              prefixIcon: AppIcons.emailIcon,
              label: 'Email',
              hintText: 'maya@vesper.film',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: _required,
            ),

            const SizedBox(height: AppSpacing.md),

            // Gender dropdown
            _buildGenderDropdown(context),

            const SizedBox(height: AppSpacing.md),

            // Password text field
            PasswordField(
              controller: _passwordController,
              prefixIcon: AppIcons.passwordIcon,
              label: 'Create password',
              hintText: 'Minimum 8 characters',
              textInputAction: TextInputAction.done,
              validator: _validatePassword,
            ),

            const SizedBox(height: AppSpacing.md),

            // Confirm password text field
            PasswordField(
              controller: _confirmPasswordController,
              prefixIcon: AppIcons.confirmPasswordIcon,
              label: 'Confirm password',
              hintText: 'Re-enter your password',
              helperText:
                  'We will send a 6-digit verification code to confirm your account.',
              textInputAction: TextInputAction.done,
              validator: _validateConfirmPassword,
            ),

            const SizedBox(height: AppSpacing.sm),

            _buildTermsCheckbox(context),

            const SizedBox(height: AppSpacing.md),

            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                final isLoading = state is AuthLoading;

                return AppButton(
                  label: 'Create account',
                  isLoading: isLoading,
                  onPressed: isLoading ? null : _submit,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Gender dropdown
  Widget _buildGenderDropdown(BuildContext context) {
    return AppDropdownField<String>(
      prefixIcon: AppIcons.genderIcon,
      label: 'Gender',
      hintText: 'Select your gender',
      value: _genderController.text.isEmpty ? null : _genderController.text,
      items: _genderOptions.map((gender) {
        return DropdownMenuItem<String>(
          value: gender,
          child: Text(gender[0].toUpperCase() + gender.substring(1)),
        );
      }).toList(),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select your gender!';
        }
        return null;
      },
      onChanged: (value) {
        setState(() {
          _genderController.text = value ?? '';
        });
      },
    );
  }

  // T & C checkbox
  Widget _buildTermsCheckbox(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return CheckboxListTile(
      value: _acceptedTerms,
      onChanged: (value) {
        setState(() {
          _acceptedTerms = value ?? false;
        });
      },
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      dense: true,
      title: Text(
        'I agree to the Vesper Terms of Service and Creator Guidelines.',
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jamz/app/router/app_router.dart';
import 'package:jamz/shared/shared.dart';

import '../providers/sign_up_view_model.dart';
import '../state/auth_form_state.dart';
import '../widgets/auth_error_listener.dart';
import '../widgets/password_strength_meter.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    context.hideKeyboard();
    final user = await ref.read(signUpViewModelProvider.notifier).register(
          fullName: nameController.text,
          email: emailController.text,
          phone: phoneController.text,
          password: passwordController.text,
        );
    // Account exists now; `go` drops this form from the back stack.
    if (user != null && mounted) context.go(AppRoutes.signUpSetup);
  }

  @override
  Widget build(BuildContext context) {
    final AuthFormState state = ref.watch(signUpViewModelProvider);
    final SignUpViewModel viewModel = ref.read(
      signUpViewModelProvider.notifier,
    );
    listenForAuthErrors(ref, context, signUpViewModelProvider);

    return AppScreenLayout(
      footer: AppFooterPrompt(
        text: 'Already have an account?',
        actionText: 'Log in',
        onTap: () => context.pushReplacement(AppRoutes.login),
      ),
      children: [
        const Row(
          children: [
            AppBackButton(),
            Spacer(),
            Flexible(
              flex: 0,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AppStepIndicator(current: 1, total: 2),
              ),
            ),
          ],
        ),
        context.vGap(32),
        const AppHeader(
          title: 'Create your account',
          subtitle: 'It takes less than a minute.',
        ),
        context.vGap(24),
        AppOutlinedButton.google(
          text: 'Sign up with Google',
          onPressed: state.isLoading ? null : viewModel.signInWithGoogle,
        ),
        context.vGap(24),
        const AppTextDivider(text: 'or with email'),
        context.vGap(20),
        AppTextField(
          label: 'Full name',
          controller: nameController,
          hintText: 'Your name',
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          errorText: state.errorFor(AuthFields.fullName),
          onChanged: (_) => viewModel.clearFieldError(AuthFields.fullName),
        ),
        context.vGap(20),
        AppTextField(
          label: 'Email',
          controller: emailController,
          hintText: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          errorText: state.errorFor(AuthFields.email),
          onChanged: (_) => viewModel.clearFieldError(AuthFields.email),
        ),
        context.vGap(20),
        AppTextField(
          label: 'Phone',
          controller: phoneController,
          hintText: '+91 98765 43210',
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.telephoneNumber],
          errorText: state.errorFor(AuthFields.phone),
          onChanged: (_) => viewModel.clearFieldError(AuthFields.phone),
        ),
        context.vGap(20),
        AppTextField(
          label: 'Password',
          controller: passwordController,
          hintText: 'Create a password',
          isPassword: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          errorText: state.errorFor(AuthFields.password),
          onChanged: (_) {
            viewModel.clearFieldError(AuthFields.password);
            setState(() {}); // refresh the strength meter
          },
          onSubmitted: (_) => _register(),
        ),
        context.vGap(12),
        PasswordStrengthMeter(password: passwordController.text),
        context.vGap(24),
        AppPrimaryButton(
          text: 'Create account',
          isLoading: state.isLoading,
          onPressed: _register,
        ),
      ],
    );
  }
}

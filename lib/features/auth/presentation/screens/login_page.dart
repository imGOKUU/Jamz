import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jamz/app/router/app_router.dart';
import 'package:jamz/shared/shared.dart';

import '../providers/login_view_model.dart';
import '../state/auth_form_state.dart';
import '../widgets/auth_error_listener.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final TextEditingController identifierController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    identifierController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    context.hideKeyboard();
    final user = await ref.read(loginViewModelProvider.notifier).login(
          identifier: identifierController.text,
          password: passwordController.text,
        );
    if (user != null && mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final AuthFormState state = ref.watch(loginViewModelProvider);
    final LoginViewModel viewModel = ref.read(loginViewModelProvider.notifier);
    listenForAuthErrors(ref, context, loginViewModelProvider);

    return AppScreenLayout(
      footer: AppFooterPrompt(
        text: 'New to Jamz?',
        actionText: 'Create account',
        onTap: () => context.pushReplacement(AppRoutes.signUp),
      ),
      children: [
        const Align(alignment: Alignment.centerLeft, child: AppBackButton()),
        context.vGap(32),
        const AppHeader(
          title: 'Welcome back',
          subtitle: 'Log in to continue to Jamz.',
        ),
        context.vGap(32),
        AppTextField(
          label: 'Email or phone',
          controller: identifierController,
          hintText: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          errorText: state.errorFor(AuthFields.identifier),
          onChanged: (_) => viewModel.clearFieldError(AuthFields.identifier),
        ),
        context.vGap(20),
        AppTextField(
          label: 'Password',
          controller: passwordController,
          hintText: 'Enter your password',
          isPassword: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          errorText: state.errorFor(AuthFields.password),
          onChanged: (_) => viewModel.clearFieldError(AuthFields.password),
          onSubmitted: (_) => _login(),
          labelTrailing: AppTextLink(text: 'Forgot password?', onTap: () {}),
        ),
        context.vGap(24),
        AppPrimaryButton(
          text: 'Log in',
          isLoading: state.isLoading,
          onPressed: _login,
        ),
        context.vGap(24),
        const AppTextDivider(text: 'or'),
        context.vGap(24),
        AppOutlinedButton.google(
          text: 'Continue with Google',
          onPressed: state.isLoading ? null : viewModel.signInWithGoogle,
        ),
      ],
    );
  }
}

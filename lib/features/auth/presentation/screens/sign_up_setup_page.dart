import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jamz/app/router/app_router.dart';
import 'package:jamz/core/core.dart';
import 'package:jamz/shared/shared.dart';

import '../../domain/entities/app_user.dart';
import '../providers/auth_session_provider.dart';

/// Sign up step 2 of 2: monthly budget, currency and reminder preferences.
/// Shown right after registration, so the user comes from the session.
class SignUpSetupPage extends ConsumerStatefulWidget {
  const SignUpSetupPage({super.key});

  @override
  ConsumerState<SignUpSetupPage> createState() => _SignUpSetupPageState();
}

class _SignUpSetupPageState extends ConsumerState<SignUpSetupPage> {
  static const List<int> _quickAmounts = [15000, 30000, 50000];

  AppCurrency _currency = AppCurrency.inr;
  bool _dailyReminder = true;
  late final TextEditingController budgetController =
      TextEditingController(text: _currency.format(_quickAmounts[1]));

  int get _budget => AppCurrency.parse(budgetController.text);

  @override
  void dispose() {
    budgetController.dispose();
    super.dispose();
  }

  void _setBudget(int amount) {
    setState(() => budgetController.text = _currency.format(amount));
  }

  void _setCurrency(AppCurrency currency) {
    final int amount = _budget;
    setState(() {
      _currency = currency;
      budgetController.text = amount == 0 ? '' : currency.format(amount);
    });
  }

  void _finishSetup() {
    // TODO: save budget/currency/reminder once the API has an endpoint.
    debugPrint(
      'Setup: budget=$_budget ${_currency.code}, reminder=$_dailyReminder',
    );
    context.go(AppRoutes.home);
  }

  void _skip() => context.go(AppRoutes.home);

  @override
  Widget build(BuildContext context) {
    final AppUser? user = ref.watch(authSessionProvider).value;
    final String firstName =
        (user?.firstName.isNotEmpty ?? false) ? user!.firstName : 'there';

    return AppScreenLayout(
      children: [
        const AppStepIndicator(current: 2, total: 2, spread: true),
        context.vGap(20),
        AppSuccessBanner(
          title: 'Account created',
          subtitle: user == null ? null : '${user.email} is registered',
        ),
        context.vGap(28),
        AppHeader(
          title: "Hi $firstName, let's set your monthly budget",
          subtitle:
              'We use it to show how much you have left. Change it any time.',
        ),
        context.vGap(28),
        AppAmountField(
          label: 'Monthly budget',
          controller: budgetController,
          currency: _currency,
          onChanged: (_) => setState(() {}),
        ),
        context.vGap(12),
        Wrap(
          spacing: context.r(10),
          runSpacing: context.r(10),
          children: [
            for (final int amount in _quickAmounts)
              AppChoiceChip(
                label: _currency.formatWithSymbol(amount),
                selected: _budget == amount,
                onTap: () => _setBudget(amount),
              ),
          ],
        ),
        context.vGap(24),
        AppDropdownField<AppCurrency>(
          label: 'Currency',
          value: _currency,
          items: AppCurrency.all,
          itemLabel: (currency) => currency.label,
          onChanged: _setCurrency,
        ),
        context.vGap(20),
        AppToggleTile(
          icon: Icons.notifications_none_rounded,
          title: 'Daily reminder',
          subtitle: 'Nudge me at 9:00 PM to log expenses',
          value: _dailyReminder,
          onChanged: (value) => setState(() => _dailyReminder = value),
        ),
        context.vGap(28),
        AppPrimaryButton(
          text: 'Finish setup',
          onPressed: _budget > 0 ? _finishSetup : null,
        ),
        context.vGap(12),
        Center(
          child: TextButton(
            onPressed: _skip,
            child: const Text('Skip for now'),
          ),
        ),
      ],
    );
  }
}

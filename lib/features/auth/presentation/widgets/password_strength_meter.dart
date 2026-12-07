import 'package:flutter/material.dart';
import 'package:jamz/core/core.dart';
import 'package:jamz/shared/shared.dart';

/// Four-bar password strength meter with a hint line.
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.password});

  final String password;

  /// 0–4: one point each for 8+ chars, a number, a symbol, mixed case.
  static int scoreOf(String password) {
    if (password.isEmpty) return 0;
    int score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'\d').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[A-Z]').hasMatch(password)) {
      score++;
    }
    return score;
  }

  @override
  Widget build(BuildContext context) {
    final int score = scoreOf(password);
    final (String label, Color color) = switch (score) {
      0 || 1 => ('Weak password', AppColors.error),
      2 => ('Fair password', AppColors.warning),
      3 => ('Good password', AppColors.success),
      _ => ('Strong password', AppColors.success),
    };
    const String requirement = '8+ characters, a number and a symbol';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSegmentedBar(total: 4, filled: score, color: color),
        context.vGap(8),
        Text(
          password.isEmpty ? 'Use $requirement' : '$label · $requirement',
          style: AppTextStyles.caption.copyWith(
            color: password.isEmpty ? AppColors.textSecondary : color,
          ),
        ),
      ],
    );
  }
}

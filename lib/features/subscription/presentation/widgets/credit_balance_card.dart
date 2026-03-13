// lib/features/subscription/presentation/widgets/credit_balance_card.dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/subscription_models.dart';

class CreditBalanceCard extends StatelessWidget {
  final CreditBalance credit;
  const CreditBalanceCard({super.key, required this.credit});

  @override
  Widget build(BuildContext context) {
    if (credit.balance <= 0 && !credit.hasWelcomeBonus) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          AppColors.success.withOpacity(0.1),
          AppColors.success.withOpacity(0.05),
        ]),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success.withOpacity(0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.account_balance_wallet_rounded, color: AppColors.success),
          const SizedBox(width: 8),
          const Text('Wallet Balance',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          const Spacer(),
          Text('₹${credit.balance.toStringAsFixed(0)}',
              style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.success)),
        ]),
        const SizedBox(height: 10),
        if (credit.hasWelcomeBonus) ...[
          _Row(
            '🎁 Welcome Bonus: ₹${credit.welcomeBonusAmount.toStringAsFixed(0)}',
            AppColors.primary,
          ),
          if (credit.welcomeBonusExpiresOn != null)
            _Row(
              'Valid until: ${credit.welcomeBonusExpiresOn} · Applies to first paid month',
              AppColors.textSecondary,
            ),
          const SizedBox(height: 4),
        ],
        if (credit.referralEarned > 0) ...[
          _Row(
            '💰 Referral earnings: ₹${credit.referralEarned.toStringAsFixed(0)} from ${credit.referralCount} referrals',
            AppColors.primary,
          ),
        ],
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            '✓ Balance will be auto-applied at checkout',
            style: TextStyle(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.w500),
          ),
        ),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  final String text;
  final Color color;
  const _Row(this.text, this.color);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Text(text, style: TextStyle(fontSize: 12, color: color)),
  );
}

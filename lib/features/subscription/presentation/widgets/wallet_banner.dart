// lib/features/subscription/presentation/widgets/wallet_banner.dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class WalletBanner extends StatelessWidget {
  final double walletBalance;
  final double welcomeBonusRemaining;
  final DateTime? welcomeBonusExpiresOn;
  const WalletBanner({
    super.key, required this.walletBalance,
    required this.welcomeBonusRemaining, this.welcomeBonusExpiresOn,
  });

  @override
  Widget build(BuildContext context) {
    if (walletBalance <= 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.success.withOpacity(0.3)),
      ),
      child: Row(children: [
        const Icon(Icons.account_balance_wallet_rounded, color: AppColors.success),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('₹${walletBalance.toInt()} in Wallet',
              style: const TextStyle(
                  color: AppColors.success, fontWeight: FontWeight.w700, fontSize: 15)),
          if (welcomeBonusRemaining > 0)
            Text(
              '🎁 Includes ₹${welcomeBonusRemaining.toInt()} welcome bonus'
              '${welcomeBonusExpiresOn != null
                  ? " · expires ${_fmt(welcomeBonusExpiresOn!)}"
                  : ""}',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          const Text('Auto-applied at checkout',
              style: TextStyle(fontSize: 11, color: AppColors.textHint)),
        ])),
      ]),
    );
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
}

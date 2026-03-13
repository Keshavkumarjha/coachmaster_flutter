// lib/features/subscription/presentation/widgets/plan_card.dart
import 'package:flutter/material.dart';
import '../../../../core/constants/pricing_constants.dart';
import '../../../../core/theme/app_theme.dart';

class PlanCard extends StatelessWidget {
  final PricingTier tier;
  final bool isCurrent;
  final bool isRecommended;
  final int studentCount;
  final double walletBalance;
  final VoidCallback onSelect;
  const PlanCard({
    super.key, required this.tier, required this.isCurrent,
    required this.isRecommended, required this.studentCount,
    required this.walletBalance, required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final effective = tier.isFree ? 0 : (tier.pricePerMonth - walletBalance).clamp(0, double.infinity).toInt();
    final border = isCurrent
        ? Border.all(color: AppColors.primary, width: 2)
        : isRecommended
            ? Border.all(color: AppColors.success, width: 1.5)
            : Border.all(color: AppColors.border);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: border,
      ),
      child: Column(children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isCurrent
                ? AppColors.primary.withOpacity(0.07)
                : isRecommended
                    ? AppColors.success.withOpacity(0.06)
                    : Colors.transparent,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(tier.name, style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(width: 8),
                if (isCurrent)
                  _Badge('CURRENT', AppColors.primary),
                if (isRecommended && !isCurrent)
                  _Badge('SUGGESTED', AppColors.success),
                if (tier.isFree)
                  _Badge('FREE FOREVER', AppColors.success),
              ]),
              const SizedBox(height: 2),
              Text(tier.studentRangeLabel, style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary)),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(tier.priceLabel, style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800,
                  color: tier.isFree ? AppColors.success : AppColors.primary)),
              if (!tier.isFree && walletBalance > 0)
                Text('You pay: ₹$effective/mo',
                    style: const TextStyle(fontSize: 11, color: AppColors.success,
                        fontWeight: FontWeight.w600)),
            ]),
          ]),
        ),
        // Features
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            ...tier.features.map((f) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.success),
                const SizedBox(width: 8),
                Expanded(child: Text(f, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary))),
              ]),
            )),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: isCurrent
                  ? OutlinedButton(onPressed: null, child: const Text('Current Plan'))
                  : ElevatedButton(
                      onPressed: onSelect,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: tier.isFree ? AppColors.success : AppColors.primary,
                      ),
                      child: Text(tier.isFree ? 'Switch to Free' : 'Select Plan'),
                    ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge(this.label, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.4)),
    ),
    child: Text(label, style: TextStyle(
        color: color, fontSize: 10, fontWeight: FontWeight.w700)),
  );
}

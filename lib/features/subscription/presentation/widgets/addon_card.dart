// lib/features/subscription/presentation/widgets/addon_card.dart
import 'package:flutter/material.dart';
import '../../../../core/constants/pricing_constants.dart';
import '../../../../core/theme/app_theme.dart';

class AddonCard extends StatelessWidget {
  final PricingAddOn addon;
  final bool isActive;
  final VoidCallback onToggle;
  final int? slotCount;
  const AddonCard({
    super.key, required this.addon, required this.isActive,
    required this.onToggle, this.slotCount,
  });
  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primary : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isActive ? AppColors.primary.withOpacity(0.4) : AppColors.border),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            addon.code == 'PARENT_LOGIN' ? Icons.family_restroom : Icons.admin_panel_settings,
            color: color, size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(addon.name,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          Text(addon.description,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(addon.priceLabel,
              style: TextStyle(
                  color: isActive ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: FontWeight.w700, fontSize: 13)),
        ])),
        Switch(
          value: isActive,
          onChanged: (_) => onToggle(),
          activeColor: AppColors.primary,
        ),
      ]),
    );
  }
}

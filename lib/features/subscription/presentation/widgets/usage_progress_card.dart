// lib/features/subscription/presentation/widgets/usage_progress_card.dart
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/models/subscription_models.dart';

class UsageProgressCard extends StatelessWidget {
  final SubscriptionUsage usage;
  const UsageProgressCard({super.key, required this.usage});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Usage', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      const SizedBox(height: 12),
      _UsageRow(
        label: 'Students',
        count: usage.studentCount,
        limit: usage.studentLimit,
        color: AppColors.primary,
      ),
      const SizedBox(height: 10),
      _UsageRow(
        label: 'Teachers',
        count: usage.teacherCount,
        limit: usage.teacherLimit,
        color: AppColors.accent,
      ),
      const SizedBox(height: 10),
      _UsageRow(
        label: 'Branches',
        count: usage.branchCount,
        limit: usage.branchLimit,
        color: AppColors.warning,
      ),
    ]),
  );
}

class _UsageRow extends StatelessWidget {
  final String label;
  final int count;
  final int? limit;
  final Color color;
  const _UsageRow({required this.label, required this.count, this.limit, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = (limit != null && limit! > 0)
        ? (count / limit!).clamp(0.0, 1.0)
        : 0.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        Text('$count / ${limit ?? "∞"}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: pct,
          backgroundColor: AppColors.surfaceAlt,
          valueColor: AlwaysStoppedAnimation<Color>(
              pct > 0.85 ? AppColors.danger : color),
          minHeight: 6,
        ),
      ),
    ]);
  }
}

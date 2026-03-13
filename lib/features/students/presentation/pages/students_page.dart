// lib/features/students/presentation/pages/students_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_skeleton.dart';
import '../controllers/students_controller.dart';

class StudentsPage extends ConsumerStatefulWidget {
  const StudentsPage({super.key});
  @override ConsumerState<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends ConsumerState<StudentsPage> {
  final _search = TextEditingController();
  final _scroll  = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
      ref.read(studentsControllerProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state   = ref.watch(studentsControllerProvider);
    final batches = ref.watch(batchFilterProvider);
    final loading = ref.watch(studentsLoadingMoreProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Students'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'Export',
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: () => context.push('/students/add'),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w700)),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
      ),
      body: Column(children: [
        // ── Search + batch filter bar ─────────────────────────────────────
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Column(children: [
            // Search field
            TextField(
              controller: _search,
              onChanged: (v) =>
                  ref.read(studentsControllerProvider.notifier).search(v),
              decoration: InputDecoration(
                hintText: 'Search by name or mobile…',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _search.clear();
                          ref.read(studentsControllerProvider.notifier).search('');
                        }),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
            const SizedBox(height: 8),
            // Batch filter chips
            batches.when(
              data: (bs) => bs.isEmpty ? const SizedBox.shrink() : SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: bs.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, i) {
                    if (i == 0) return _BatchChip(label: 'All',
                        onTap: () => ref.read(studentsControllerProvider.notifier).filterBatch(null));
                    final b = bs[i - 1];
                    return _BatchChip(label: b,
                        onTap: () => ref.read(studentsControllerProvider.notifier).filterBatch(b));
                  },
                ),
              ),
              loading: () => const SizedBox(height: 34),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ]),
        ),

        // ── Body ──────────────────────────────────────────────────────────
        Expanded(child: RefreshIndicator(
          onRefresh: () => ref.read(studentsControllerProvider.notifier).refresh(),
          child: state.when(
            loading: () => const StudentSkeletonList(),
            error: (e, _) => ErrorView(e,
                onRetry: () => ref.read(studentsControllerProvider.notifier).refresh()),
            data: (students) => students.isEmpty
                ? _EmptyState(hasSearch: _search.text.isNotEmpty)
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(12),
                    itemCount: students.length + (loading ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (i == students.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        );
                      }
                      return _StudentCard(student: students[i]);
                    },
                  ),
          ),
        )),
      ]),
    );
  }
}

// ── Batch chip ────────────────────────────────────────────────────────────────
class _BatchChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _BatchChip({required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.25)),
      ),
      child: Text(label,
          style: const TextStyle(color: AppColors.primary,
              fontSize: 12, fontWeight: FontWeight.w600)),
    ),
  );
}

// ── Student card ──────────────────────────────────────────────────────────────
class _StudentCard extends StatelessWidget {
  final StudentSummary student;
  const _StudentCard({required this.student});

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: AppColors.primary.withOpacity(0.12),
        child: Text(student.initials,
            style: const TextStyle(
                color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 14)),
      ),
      title: Text(student.fullName,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(
        [
          if (student.rollNo != null) student.rollNo!,
          student.mobile,
        ].join(' · '),
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _StatusBadge(student.status),
          const SizedBox(height: 4),
          if (student.batchName != null)
            Text(student.batchName!,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textHint)),
        ],
      ),
      onTap: () => context.push('/students/${student.id}'),
    ),
  );
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge(this.status);
  @override
  Widget build(BuildContext context) {
    final isActive = status == 'ACTIVE';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: (isActive ? AppColors.success : AppColors.textHint).withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(status,
          style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.w700,
              color: isActive ? AppColors.success : AppColors.textHint)),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final bool hasSearch;
  const _EmptyState({this.hasSearch = false});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(hasSearch ? Icons.search_off_rounded : Icons.group_outlined,
          size: 56, color: AppColors.textHint),
      const SizedBox(height: 16),
      Text(hasSearch ? 'No students match your search' : 'No students yet',
          style: const TextStyle(fontSize: 18,
              fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
      const SizedBox(height: 8),
      if (!hasSearch)
        const Text('Tap + Add to enrol your first student',
            style: TextStyle(color: AppColors.textHint, fontSize: 13)),
    ]),
  );
}

// ── Skeleton placeholder while loading ────────────────────────────────────────
class StudentSkeletonList extends StatelessWidget {
  const StudentSkeletonList({super.key});
  @override
  Widget build(BuildContext context) => ListView.builder(
    padding: const EdgeInsets.all(12),
    itemCount: 8,
    itemBuilder: (_, __) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LoadingSkeleton(height: 72, borderRadius: 12),
    ),
  );
}

// lib/features/students/presentation/controllers/students_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/mock/mock_data.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class StudentSummary {
  final int id;
  final String fullName;
  final String mobile;
  final String? rollNo;
  final String? batchName;
  final String status;
  final String? photoUrl;
  final double? attendancePct;

  const StudentSummary({
    required this.id, required this.fullName, required this.mobile,
    this.rollNo, this.batchName, required this.status,
    this.photoUrl, this.attendancePct,
  });

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
  }

  factory StudentSummary.fromJson(Map<String, dynamic> j) => StudentSummary(
    id: j['id'] ?? 0,
    fullName: j['full_name'] ?? j['name'] ?? '',
    mobile: j['mobile'] ?? '',
    rollNo: j['roll_no'],
    batchName: j['batch_name'],
    status: j['status'] ?? 'ACTIVE',
    photoUrl: j['photo'],
    attendancePct: (j['attendance_pct'] as num?)?.toDouble(),
  );
}

// ── Batch filter chips ────────────────────────────────────────────────────────
final batchFilterProvider = FutureProvider<List<String>>((ref) async {
  if (AppConstants.useMockData) {
    await Future.delayed(const Duration(milliseconds: 200));
    return MockStudents.batches;
  }
  final api = ref.read(apiClientProvider);
  try {
    final res = await api.get(ApiEndpoints.batches);
    return (res.data['results'] as List? ?? [])
        .map((b) => b['name'].toString())
        .toList();
  } catch (_) {
    return [];
  }
});

// Loading-more flag
final studentsLoadingMoreProvider = StateProvider<bool>((ref) => false);

// ── Students list controller ──────────────────────────────────────────────────
final studentsControllerProvider =
    StateNotifierProvider<StudentsController, AsyncValue<List<StudentSummary>>>(
        (ref) => StudentsController(ref.read(apiClientProvider)));

class StudentsController
    extends StateNotifier<AsyncValue<List<StudentSummary>>> {
  final dynamic _client;
  String _query = '';
  String? _batch;
  int _page = 1;
  bool _hasMore = true;

  StudentsController(this._client) : super(const AsyncLoading()) {
    _load(reset: true);
  }

  Future<void> _load({bool reset = true}) async {
    if (reset) {
      _page = 1;
      _hasMore = true;
      state = const AsyncLoading();
    }
    try {
      List<StudentSummary> list;
      bool hasMore;

      if (AppConstants.useMockData) {
        await Future.delayed(Duration(milliseconds: reset ? 500 : 300));
        list = MockStudents.query(_query, _batch, page: _page);
        hasMore = (_page * AppConstants.pageSize) < MockStudents.count(_query, _batch);
      } else {
        final res = await _client.get(ApiEndpoints.students, queryParams: {
          'page': _page,
          'page_size': AppConstants.pageSize,
          if (_query.isNotEmpty) 'search': _query,
          if (_batch != null) 'batch': _batch,
        });
        final data = res.data ?? {};
        list = (data['results'] as List? ?? [])
            .map((j) => StudentSummary.fromJson(j))
            .toList();
        hasMore = data['next'] != null;
      }

      _hasMore = hasMore;
      if (reset) {
        state = AsyncData(list);
      } else {
        state = AsyncData([...(state.value ?? []), ...list]);
      }
    } catch (e, s) {
      if (reset) state = AsyncError(e, s);
    }
  }

  void search(String q)       { _query = q; _load(reset: true); }
  void filterBatch(String? b) { _batch = b; _load(reset: true); }
  Future<void> refresh()      => _load(reset: true);

  void loadMore() {
    if (_hasMore) { _page++; _load(reset: false); }
  }
}

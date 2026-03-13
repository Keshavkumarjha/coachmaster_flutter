// lib/core/network/paginated_response.dart
class PaginatedResponse<T> {
  final int count;
  final String? next;
  final String? previous;
  final List<T> results;
  const PaginatedResponse({
    required this.count, this.next, this.previous, required this.results,
  });
  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json, T Function(Map<String, dynamic>) fromJson,
  ) => PaginatedResponse(
    count: json['count'] ?? 0,
    next: json['next'],
    previous: json['previous'],
    results: (json['results'] as List? ?? [])
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList(),
  );
  bool get hasMore => next != null;
}

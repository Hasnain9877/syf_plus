class PageResult<T> {
  const PageResult({
    required this.items,
    required this.currentPage,
    required this.hasMore,
    this.totalPages,
    this.totalItems,
  });

  final List<T> items;
  final int currentPage;
  final int? totalPages;
  final int? totalItems;
  final bool hasMore;

  factory PageResult.fromJson(dynamic json, T Function(dynamic) decoder) {
    final root = json is Map ? Map<String, dynamic>.from(json) : <String, dynamic>{'data': json};
    final nested = root['data'] is Map ? Map<String, dynamic>.from(root['data'] as Map) : root;
    final rawItems = nested['data'] ?? nested['items'] ?? root['items'] ?? root['data'];
    final items = rawItems is List ? rawItems.map(decoder).toList() : <T>[];
    final current = _int(nested['current_page'] ?? nested['page']) ?? 1;
    final totalPages = _int(nested['last_page'] ?? nested['total_page'] ?? nested['total_pages']);
    final more = nested['more_page'] ?? nested['has_more'];
    return PageResult<T>(
      items: items,
      currentPage: current,
      totalPages: totalPages,
      totalItems: _int(nested['total']),
      hasMore: more == true || more == 1 || (totalPages != null && current < totalPages),
    );
  }

  static int? _int(dynamic value) => value is int ? value : int.tryParse('$value');
}

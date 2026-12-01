class PagedResponse<T> {
  final List<T> items;
  final int totalElements;
  final int totalPages;
  final int currentPage;

  PagedResponse({
    required this.items,
    required this.totalElements,
    required this.totalPages,
    required this.currentPage,
  });

  factory PagedResponse.fromHateoasJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonItem,
  ) {
    final List<T> parsedItems = [];

    final embedded = json['_embedded'];
    if (embedded is Map<String, dynamic>) {
      for (final value in embedded.values) {
        if (value is List) {
          for (final element in value) {
            if (element is Map<String, dynamic>) {
              parsedItems.add(fromJsonItem(element));
            }
          }
          break;
        }
      }
    } else if (json['content'] is List) {
      for (final element in (json['content'] as List)) {
        if (element is Map<String, dynamic>) {
          parsedItems.add(fromJsonItem(element));
        }
      }
    }

    final page = json['page'] as Map<String, dynamic>? ?? {};

    return PagedResponse<T>(
      items: parsedItems,
      totalElements: (page['totalElements'] as num?)?.toInt() ?? parsedItems.length,
      totalPages: (page['totalPages'] as num?)?.toInt() ?? 1,
      currentPage: (page['number'] as num?)?.toInt() ?? 0,
    );
  }
}
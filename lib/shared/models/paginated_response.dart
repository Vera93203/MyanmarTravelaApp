class PaginatedResponse<T> {
  final List<T> data;
  final int total;
  final int page;
  final int totalPages;

  const PaginatedResponse({
    required this.data,
    required this.total,
    required this.page,
    required this.totalPages,
  });
}

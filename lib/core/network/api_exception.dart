class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException({required this.message, this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';

  factory ApiException.fromDioError(dynamic error) {
    try {
      final response = error.response;
      if (response != null) {
        final data = response.data;
        final msg = data is Map ? (data['message'] ?? 'Unknown error') : 'Server error';
        return ApiException(message: msg, statusCode: response.statusCode);
      }
    } catch (_) {}
    return ApiException(message: 'Network error. Please check your connection.');
  }
}

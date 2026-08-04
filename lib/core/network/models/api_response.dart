class ApiResponse<T> {
  const ApiResponse({required this.data, this.message, this.statusCode, this.meta});

  final T data;
  final String? message;
  final int? statusCode;
  final Map<String, dynamic>? meta;

  factory ApiResponse.fromJson(
    dynamic json,
    T Function(dynamic value) decoder, {
    int? statusCode,
  }) {
    final body = json is Map ? Map<String, dynamic>.from(json) : <String, dynamic>{'data': json};
    final payload = body.containsKey('data') ? body['data'] : body;
    return ApiResponse<T>(
      data: decoder(payload),
      message: body['message']?.toString(),
      statusCode: statusCode ?? _asInt(body['status']),
      meta: body['meta'] is Map ? Map<String, dynamic>.from(body['meta'] as Map) : null,
    );
  }

  static int? _asInt(dynamic value) => value is int ? value : int.tryParse('$value');
}

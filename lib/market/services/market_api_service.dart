import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../utils/constant.dart';

class MarketApiService {
  MarketApiService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<Map<String, dynamic>> bootstrap({int? zoneId, double? latitude, double? longitude}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${Constant.baseurl}syf-market/bootstrap',
      queryParameters: {if (zoneId != null) 'zone_id': zoneId, if (latitude != null) 'latitude': latitude, if (longitude != null) 'longitude': longitude},
    );
    return _unwrap(response.data);
  }

  Future<Map<String, dynamic>> listings({
    int? zoneId,
    String? serviceType,
    String? search,
    int page = 1,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${Constant.baseurl}syf-market/listings',
      queryParameters: {
        if (zoneId != null) 'zone_id': zoneId,
        if (serviceType != null && serviceType.isNotEmpty) 'service_type': serviceType,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        'page': page,
      },
    );
    return _unwrap(response.data);
  }

  Future<Map<String, dynamic>> createOrder({
    required int zoneId,
    required String serviceType,
    required String customerName,
    String? pickupAddress,
    String? deliveryAddress,
    List<Map<String, dynamic>> items = const [],
    Map<String, dynamic>? metadata,
    String paymentMethod = 'cash',
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '${Constant.baseurl}syf-market/orders',
      data: {
        'zone_id': zoneId,
        'service_type': serviceType,
        'customer_name': customerName,
        'items': items,
        if (pickupAddress != null && pickupAddress.isNotEmpty) 'pickup_address': pickupAddress,
        if (deliveryAddress != null && deliveryAddress.isNotEmpty) 'delivery_address': deliveryAddress,
        if (metadata != null) 'metadata': metadata,
        'payment_method': paymentMethod,
      },
      options: Options(headers: {
        'X-Social-User-ID': Constant.userID?.toString() ?? '0',
      }),
    );
    return _unwrap(response.data);
  }

  Future<Map<String, dynamic>> myOrders() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${Constant.baseurl}syf-market/my-orders',
      options: Options(headers: {
        'X-Social-User-ID': Constant.userID?.toString() ?? '0',
      }),
    );
    return _unwrap(response.data);
  }

  Future<List<Map<String, dynamic>>> applicationRequirements({
    required String applicationType,
    String? serviceType,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${Constant.baseurl}syf-market/applications/requirements',
      queryParameters: {
        'application_type': applicationType,
        if (serviceType != null) 'service_type': serviceType,
      },
    );
    final data = _unwrap(response.data);
    final value = data['requirements'];
    return value is List
        ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : <Map<String, dynamic>>[];
  }

  Future<Map<String, dynamic>> submitPartnerApplication(FormData formData) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '${Constant.baseurl}syf-market/applications',
      data: formData,
      options: Options(headers: {
        'X-Social-User-ID': Constant.userID?.toString() ?? '0',
        'Content-Type': 'multipart/form-data',
      }),
    );
    return _unwrap(response.data);
  }

  Future<List<Map<String, dynamic>>> partnerApplicationStatus() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${Constant.baseurl}syf-market/applications/status',
      options: Options(headers: {
        'X-Social-User-ID': Constant.userID?.toString() ?? '0',
      }),
    );
    final data = _unwrap(response.data);
    final value = data['value'];
    return value is List
        ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : <Map<String, dynamic>>[];
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic>? body) {
    if (body == null) throw const FormatException('Empty SYF Market response.');
    final status = int.tryParse('${body['status'] ?? 0}') ?? 0;
    if (status != 200) {
      throw DioException(
        requestOptions: RequestOptions(),
        message: (body['message'] ?? 'Unable to load SYF Market.').toString(),
      );
    }
    final data = body['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{'value': data};
  }
}

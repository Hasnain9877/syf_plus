import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../utils/constant.dart';
import '../models/remittance_models.dart';

class RemittanceApiService {
  RemittanceApiService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;
  final Dio _dio;

  Options get _options => Options(
    headers: {
      'Accept': 'application/json',
      if ((Constant.webToken ?? '').isNotEmpty)
        'Authorization': 'Bearer ${Constant.webToken}',
    },
  );

  String get _base => '${Constant.baseurl}send-money/';

  Future<Map<String, dynamic>> bootstrap() async {
    final response = await _dio.post(
      '${_base}bootstrap',
      data: {'user_id': Constant.userID},
      options: _options,
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    final data = body['data'];
    return data is Map<String, dynamic>
        ? data
        : data is Map
            ? Map<String, dynamic>.from(data)
            : body;
  }

  Future<RemittanceQuote> quote(int corridorId, double amount) async {
    final response = await _dio.post(
      '${_base}quote',
      data: {
        'sender_id': Constant.userID,
        'corridor_id': corridorId,
        'send_amount': amount,
      },
      options: _options,
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    return RemittanceQuote.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<RemittanceTransfer> createTransfer({
    required int recipientId,
    required int corridorId,
    required double amount,
    required String fundingMethod,
    required String sourceOfFunds,
    required String purposeOfSending,
  }) async {
    final response = await _dio.post(
      '${_base}transfers',
      data: {
        'sender_id': Constant.userID,
        'recipient_id': recipientId,
        'corridor_id': corridorId,
        'send_amount': amount,
        'funding_method': fundingMethod,
        'source_of_funds': sourceOfFunds,
        'purpose_of_sending': purposeOfSending,
        'idempotency_key':
            '${Constant.userID}-${DateTime.now().microsecondsSinceEpoch}',
      },
      options: _options,
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    return RemittanceTransfer.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<Map<String, dynamic>> createPaymentIntent(int transferId) async {
    final response = await _dio.post(
      '${_base}stripe/payment-intent',
      data: {'transfer_id': transferId, 'user_id': Constant.userID},
      options: _options,
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<RemittanceTransfer>> history() async {
    final response = await _dio.post(
      '${_base}history',
      data: {'user_id': Constant.userID},
      options: _options,
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    final page = body['data'];
    final raw = page is Map ? page['data'] : page;
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => RemittanceTransfer.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<Map<String, dynamic>>> banks(String countryIso) async {
    final response = await _dio.get(
      '${_base}banks',
      queryParameters: {'country_iso': countryIso},
      options: _options,
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    return (body['data'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<List<Map<String, dynamic>>> pickupLocations(String countryIso) async {
    final response = await _dio.get(
      '${_base}pickup-locations',
      queryParameters: {'country_iso': countryIso},
      options: _options,
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    return (body['data'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<RemittanceRecipient> saveRecipient(Map<String, dynamic> data) async {
    final response = await _dio.post(
      '${_base}recipients',
      data: {'user_id': Constant.userID, ...data},
      options: _options,
    );
    final body = Map<String, dynamic>.from(response.data as Map);
    return RemittanceRecipient.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<List<RemittanceCountryMethod>> countryMethods({
    required String countryIso,
    String forUse = 'receive',
  }) async {
    final response = await _dio.get(
      '${_base}country-methods',
      queryParameters: {'country_iso': countryIso, 'for': forUse},
      options: _options,
    );

    final body = Map<String, dynamic>.from(response.data as Map);
    final raw = body['data'];

    if (raw is! List) return const [];

    return raw
        .whereType<Map>()
        .map(
          (e) => RemittanceCountryMethod.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList();
  }

  Future<List<RemittanceCountryMethod>> withdrawalOptions({
    required String currency,
  }) async {
    final response = await _dio.post(
      '${_base}withdrawal-options',
      data: {'user_id': Constant.userID, 'currency': currency},
      options: _options,
    );

    final body = Map<String, dynamic>.from(response.data as Map);
    final raw = body['data'];

    if (raw is! List) return const [];

    return raw
        .whereType<Map>()
        .map(
          (e) => RemittanceCountryMethod.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList();
  }

  Future<RemittanceWithdrawal> withdraw({
    required int walletId,
    required int countryMethodId,
    required double amount,
    required Map<String, dynamic> destinationDetails,
  }) async {
    final response = await _dio.post(
      '${_base}withdraw',
      data: {
        'user_id': Constant.userID,
        'wallet_id': walletId,
        'country_method_id': countryMethodId,
        'amount': amount,
        'destination_details': destinationDetails,
        'idempotency_key':
            'wd-${Constant.userID}-${DateTime.now().microsecondsSinceEpoch}',
      },
      options: _options,
    );

    final body = Map<String, dynamic>.from(response.data as Map);
    return RemittanceWithdrawal.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<List<RemittanceWithdrawal>> withdrawalHistory() async {
    final response = await _dio.post(
      '${_base}withdrawal-history',
      data: {'user_id': Constant.userID},
      options: _options,
    );

    final body = Map<String, dynamic>.from(response.data as Map);
    final page = body['data'];
    final raw = page is Map ? page['data'] : page;

    if (raw is! List) return const [];

    return raw
        .whereType<Map>()
        .map((e) => RemittanceWithdrawal.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}

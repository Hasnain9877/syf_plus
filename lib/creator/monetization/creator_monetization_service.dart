import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';

import '../../utils/constant.dart';

class CreatorMonetizationService {
  CreatorMonetizationService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Options get _options => Options(
    headers: {
      'Accept': 'application/json',
      'X-Social-User-Id': Constant.userID ?? '',
      'X-Social-User-Name': Constant.fullName ?? '',
      if ((Constant.webToken ?? '').isNotEmpty)
        'Authorization': 'Bearer ${Constant.webToken}',
    },
  );

  String get _base => '${Constant.baseurl}creator-studio';
  String get _userId => Constant.userID ?? '';

  Future<Map<String, dynamic>> dashboard() async {
    final results = await Future.wait([
      _dio.post(
        '$_base/eligibility',
        data: {'user_id': _userId},
        options: _options,
      ),
      _dio.post(
        '$_base/dashboard',
        data: {'user_id': _userId},
        options: _options,
      ),
    ]);

    final eligibilityBody = _asMap(results[0].data);
    final dashboardBody = _asMap(results[1].data);
    final eligibility = _asMap(eligibilityBody['eligibility']);
    final application = _asMap(
      dashboardBody['application'] ?? eligibilityBody['application'],
    );
    final wallet = _asMap(dashboardBody['wallet']);
    final recent = _asList(dashboardBody['recent']);

    double paidByType(String type) => recent
        .where((item) => item['type']?.toString() == type)
        .where((item) => item['status']?.toString() == 'paid')
        .fold<double>(0, (sum, item) => sum + _number(item['creator_net']));

    final followers = _integer(eligibility['followers']);
    final likes = _integer(eligibility['likes']);
    final requiredFollowers = _integer(eligibility['followers_required']);
    final requiredLikes = _integer(eligibility['likes_required']);
    final status = application['status']?.toString() ?? 'not_applied';
    final approved = dashboardBody['monetized'] == true || status == 'approved';

    return {
      'monetization_enabled': approved,
      'manually_approved':
          approved &&
          (application['message']?.toString().contains('directly by admin') ??
              false),
      'followers': followers,
      'total_likes': likes,
      'required_followers': requiredFollowers,
      'required_total_likes': requiredLikes,
      'meets_requirements': eligibility['eligible'] == true,
      'followers_progress': requiredFollowers <= 0
          ? 0.0
          : (followers / requiredFollowers).clamp(0.0, 1.0),
      'likes_progress': requiredLikes <= 0
          ? 0.0
          : (likes / requiredLikes).clamp(0.0, 1.0),
      'application_status': status,
      'admin_note': application['admin_note']?.toString() ?? '',
      'total_earnings': _number(wallet['lifetime_earnings']),
      'available_balance': _number(wallet['available_balance']),
      'pending_balance': _number(wallet['pending_balance']),
      'tips_earnings': paidByType('tip'),
      'donation_earnings': paidByType('donation'),
      'premium_earnings': paidByType('premium_unlock'),
      'transactions': recent,
      'platform_commission_percent': 45,
      'creator_share_percent': 55,
    };
  }

  Future<void> applyForMonetization({
    String legalName = '',
    String country = '',
    String message = '',
  }) async {
    await _dio.post(
      '$_base/apply',
      data: {
        'user_id': _userId,
        'legal_name': legalName,
        'country': country,
        'message': message,
      },
      options: _options,
    );
  }

  Future<void> sendSupport({
    required String creatorId,
    required double amount,
    required String type,
    String message = '',
  }) async {
    await _dio.post(
      '$_base/support',
      data: {
        'user_id': _userId,
        'creator_id': creatorId,
        'amount': amount,
        'type': type,
        'message': message,
      },
      options: _options,
    );
  }

  Future<void> requestWithdrawal({
    required double amount,
    required String method,
    required Map<String, dynamic> payoutDetails,
  }) async {
    await _dio.post(
      '$_base/withdrawal',
      data: {
        'user_id': _userId,
        'amount': amount,
        'method': method,
        'payout_details': payoutDetails,
      },
      options: _options,
    );
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return <String, dynamic>{};
  }

  List<Map<String, dynamic>> _asList(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  double _number(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  int _integer(dynamic value) => _number(value).round();
}

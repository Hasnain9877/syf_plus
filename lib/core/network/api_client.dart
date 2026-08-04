import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'dart:async';
import '../../utils/constant.dart';
import '../performance/adaptive_performance.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/error_interceptor.dart';
import 'interceptors/request_coalescing_interceptor.dart';

class ApiClient {
  ApiClient._(this.dio);

  final Dio dio;

  static final ApiClient instance = ApiClient.create(baseUrl: Constant.baseurl);

  factory ApiClient.create({String? baseUrl, Dio? dio}) {
    final client = dio ?? Dio();
    client.options = client.options.copyWith(
      baseUrl: baseUrl ?? client.options.baseUrl,
      connectTimeout: AdaptivePerformance.instance.connectTimeout,
      sendTimeout: const Duration(minutes: 5),
      receiveTimeout: AdaptivePerformance.instance.receiveTimeout,
      responseType: ResponseType.json,
      validateStatus: (status) => status != null && status >= 200 && status < 300,
    );
    client.interceptors.removeWhere(
      (item) => item is AuthInterceptor || item is ErrorInterceptor ||
          item is RequestCoalescingInterceptor || item is PrettyDioLogger,
    );
    client.interceptors.add(_SyfPerformanceInterceptor(client));
    client.interceptors.add(AuthInterceptor());
    client.interceptors.add(RequestCoalescingInterceptor());
    client.interceptors.add(ErrorInterceptor());
    if (kDebugMode) {
      client.interceptors.add(PrettyDioLogger(requestHeader: false, requestBody: true, responseBody: true, compact: true));
    }
    return ApiClient._(client);
  }
}


class _SyfPerformanceInterceptor extends Interceptor {
  _SyfPerformanceInterceptor(this.dio);

  final Dio dio;
  int get _maxRetries => AdaptivePerformance.instance.maxRetries;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.putIfAbsent('Accept-Encoding', () => 'gzip');
    options.headers.putIfAbsent('X-SYF-Compact', () => '1');
    options.headers.putIfAbsent('X-SYF-Client', () => 'flutter-optimization-v5-universal');
    options.headers['X-SYF-Network-Profile'] =
        AdaptivePerformance.instance.networkProfile;
    options.headers['X-SYF-Data-Saver'] =
        AdaptivePerformance.instance.dataSaverEnabled ? '1' : '0';
    options.headers['X-SYF-Preferred-Page-Size'] =
        AdaptivePerformance.instance.preferredPageSize.toString();
    options.headers['X-SYF-Background-Sync'] =
        AdaptivePerformance.instance.allowBackgroundSync ? '1' : '0';
    options.headers['X-SYF-Lite-Mode'] =
        AdaptivePerformance.instance.liteModeEnabled ? '1' : '0';
    options.headers['X-SYF-Android-Compatibility'] = 'android-7-plus';
    options.headers['X-SYF-Reduce-Animations'] =
        AdaptivePerformance.instance.reduceAnimations ? '1' : '0';
    options.connectTimeout = AdaptivePerformance.instance.connectTimeout;
    options.receiveTimeout = AdaptivePerformance.instance.receiveTimeout;
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempts = (options.extra['syf_retry_count'] as int?) ?? 0;
    final status = err.response?.statusCode;
    final method = options.method.toUpperCase();
    final path = options.uri.path;
    const readOnlyPostEndpoints = <String>{
      'get_feed',
      'get_reels_list',
      'get_story',
      'get_notification',
      'get_profile',
      'get_suggestion_list',
      'get_user_feed',
      'get_user_reels',
      'get_reels_by_music',
      'get_reels_by_hashtag',
      'get_bookmark_list',
      'get_app_setting',
    };
    final parts = path.split('/').where((part) => part.isNotEmpty).toList();
    final endpoint = parts.isEmpty ? '' : parts.last;
    final retryableMethod = method == 'GET' ||
        (method == 'POST' && readOnlyPostEndpoints.contains(endpoint));
    final retryableStatus = status == null || status == 408 || status == 429 ||
        status == 500 || status == 502 || status == 503 || status == 504;

    if (!retryableMethod || !retryableStatus || attempts >= _maxRetries) {
      handler.next(err);
      return;
    }

    final retryAfter = int.tryParse(
      err.response?.headers.value('retry-after') ?? '',
    );
    final delay = retryAfter != null
        ? Duration(seconds: retryAfter.clamp(1, 10))
        : Duration(milliseconds: 700 * (attempts + 1));
    await Future<void>.delayed(delay);

    try {
      options.extra['syf_retry_count'] = attempts + 1;
      final response = await dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}

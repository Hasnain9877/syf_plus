import 'dart:async';

import 'package:dio/dio.dart';

/// Prevents multiple widgets from sending the same read request at once.
///
/// This reduces radio/feed/reels/marketplace bursts during rebuilds without
/// caching mutations or exposing data between signed-in users.
class RequestCoalescingInterceptor extends Interceptor {
  RequestCoalescingInterceptor({this.memoryTtl = const Duration(seconds: 20)});

  final Duration memoryTtl;
  final Map<String, Future<Response<dynamic>>> _inFlight = {};
  final Map<String, _CachedResponse> _memory = {};

  bool _isSafeRead(RequestOptions options) {
    final method = options.method.toUpperCase();
    if (method == 'GET') return true;
    if (method != 'POST') return false;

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
    final parts = options.uri.pathSegments.where((part) => part.isNotEmpty).toList();
    return parts.isNotEmpty && readOnlyPostEndpoints.contains(parts.last);
  }

  String _key(RequestOptions options) {
    final auth = options.headers['Authorization']?.toString() ?? '';
    return '${options.method}|${options.uri}|${options.data}|$auth';
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_isSafeRead(options) || options.extra['syf_skip_memory_cache'] == true) {
      handler.next(options);
      return;
    }

    final key = _key(options);
    final cached = _memory[key];
    if (cached != null && DateTime.now().difference(cached.savedAt) <= memoryTtl) {
      handler.resolve(_cloneResponse(cached.response, options));
      return;
    }

    // Mark the request so onResponse can store it. Actual in-flight sharing is
    // performed by ApiClient.readCoalesced for callers that opt into it.
    options.extra['syf_cache_key'] = key;
    handler.next(options);
  }

  Response<dynamic> _cloneResponse(
    Response<dynamic> response,
    RequestOptions requestOptions,
  ) {
    return Response<dynamic>(
      requestOptions: requestOptions,
      data: response.data,
      headers: response.headers,
      isRedirect: response.isRedirect,
      statusCode: response.statusCode,
      statusMessage: response.statusMessage,
      redirects: response.redirects,
      extra: Map<String, dynamic>.from(response.extra),
    );
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final key = response.requestOptions.extra['syf_cache_key'] as String?;
    if (key != null && response.statusCode == 200) {
      _memory[key] = _CachedResponse(response, DateTime.now());
      _trim();
    }
    handler.next(response);
  }

  Future<Response<T>> coalesce<T>(String key, Future<Response<T>> Function() loader) async {
    final existing = _inFlight[key];
    if (existing != null) return (await existing) as Response<T>;

    final future = loader();
    _inFlight[key] = future as Future<Response<dynamic>>;
    try {
      return await future;
    } finally {
      _inFlight.remove(key);
    }
  }

  void clear() {
    _memory.clear();
    _inFlight.clear();
  }

  void _trim() {
    if (_memory.length <= 80) return;
    final keys = _memory.keys.take(_memory.length - 60).toList();
    for (final key in keys) {
      _memory.remove(key);
    }
  }
}

class _CachedResponse {
  const _CachedResponse(this.response, this.savedAt);
  final Response<dynamic> response;
  final DateTime savedAt;
}

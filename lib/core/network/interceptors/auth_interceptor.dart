import 'package:dio/dio.dart';
import '../auth/auth_headers.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.addAll(AuthHeaders.current());
    handler.next(options);
  }
}

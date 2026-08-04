import 'package:dio/dio.dart';
import '../errors/api_exception.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final exception = ApiException.fromDio(err);
    handler.next(err.copyWith(error: exception));
  }
}

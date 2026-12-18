import 'package:dio/dio.dart';

import '../../utils/logger.dart';

/// Logs HTTP requests, responses, and errors via [AppLogger].
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.debug(
      '--> ${options.method} ${options.uri}',
      name: 'Network',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    AppLogger.debug(
      '<-- ${response.statusCode} ${response.requestOptions.method} ${response.requestOptions.uri}',
      name: 'Network',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.warning(
      '<-- ERROR ${err.response?.statusCode ?? err.type.name} ${err.requestOptions.method} ${err.requestOptions.uri}',
      error: err,
      name: 'Network',
    );
    handler.next(err);
  }
}

import 'package:dio/dio.dart';

typedef TokenReader = Future<String?> Function();

/// Attaches the bearer token (when available) to outgoing requests.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({this.readToken});

  final TokenReader? readToken;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await readToken?.call();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

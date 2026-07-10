// lib/core/network/dio_client.dart

import 'package:dio/dio.dart';
import '../constants/app_constants.dart';

class DioClient {
  DioClient._();
  static final DioClient instance = DioClient._();

  late final Dio _dio;
  Dio get dio => _dio;

  void init({String? accessToken}) {
    _dio = Dio(
      BaseOptions(
        baseUrl:        ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept':       'application/json',
        },
      ),
    );

    _dio.interceptors.addAll([
      _AuthInterceptor(accessToken: accessToken),
      LogInterceptor(
        request:      true,
        responseBody: true,
        error:        true,
        logPrint:     (o) => debugPrint('[DIO] $o'),
      ),
    ]);
  }

  void updateToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearToken() {
    _dio.options.headers.remove('Authorization');
  }

  // ignore: invalid_use_of_visible_for_testing_member
  void debugPrint(String msg) => print(msg);
}

class _AuthInterceptor extends Interceptor {
  final String? accessToken;
  _AuthInterceptor({this.accessToken});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (accessToken != null && accessToken!.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // TODO: call refresh token endpoint, retry request
      // final newToken = await _authRepo.refresh();
      // err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
      // final response = await dio.fetch(err.requestOptions);
      // return handler.resolve(response);
    }
    super.onError(err, handler);
  }
}

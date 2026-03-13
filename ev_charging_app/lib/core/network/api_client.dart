import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../utils/logger.dart';

Dio createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: AppConstants.apiTimeout,
      receiveTimeout: AppConstants.apiTimeout,
      headers: {'Content-Type': 'application/json'},
    ),
  );

  // JWT auth interceptor
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        try {
          final token =
              await FirebaseAuth.instance.currentUser?.getIdToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
        } catch (_) {}
        handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401) {
          // Token expired — refresh and retry once
          try {
            final token = await FirebaseAuth.instance.currentUser
                ?.getIdToken(true);
            if (token != null) {
              e.requestOptions.headers['Authorization'] = 'Bearer $token';
              final response = await dio.fetch(e.requestOptions);
              return handler.resolve(response);
            }
          } catch (_) {}
        }
        AppLogger.error('API error: ${e.message}');
        handler.next(e);
      },
    ),
  );

  // Logging interceptor (debug only)
  assert(() {
    dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: false,
      logPrint: (o) => AppLogger.info(o.toString()),
    ));
    return true;
  }());

  return dio;
}

final dioProvider = Provider<Dio>((ref) => createDio());

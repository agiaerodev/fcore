import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../http/api_exception.dart';

/// Anonymous reads without session interceptors or auth tokens.
class PassengerPublicApi {
  static final _cache = CacheOptions(
    store: MemCacheStore(),
    policy: CachePolicy.forceCache,
    maxStale: const Duration(hours: 1),
  );
  static final _dio = Dio(
    BaseOptions(
      baseUrl: '${dotenv.env['API_ROUTE'] ?? ''}/api',
      headers: {'Accept': 'application/json'},
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
    ),
  )..interceptors.add(DioCacheInterceptor(options: _cache));

  static Future<dynamic> get(
    String route, {
    Map<String, dynamic>? params,
    bool refresh = false,
  }) async {
    final query = Map<String, dynamic>.from(params ?? {});
    if (query['filter'] is Map) {
      query['filter'] = jsonEncode(query['filter']);
    }
    try {
      final response = await _dio.get<dynamic>(
        route,
        queryParameters: query,
        options: _cache
            .copyWith(
              policy: refresh
                  ? CachePolicy.refreshForceCache
                  : CachePolicy.forceCache,
            )
            .toOptions(),
      );
      return response.data;
    } on DioException catch (error) {
      if (error.response != null) {
        throw ApiException.fromResponse(
          error.response?.statusCode,
          error.response?.data,
        );
      }
      rethrow;
    }
  }
}

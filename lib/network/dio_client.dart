import 'package:dio/dio.dart';
import 'package:free_video/core/constants/api_constants.dart';
import 'package:free_video/core/utils/logger_util.dart';
import 'package:free_video/network/base_response.dart';

/// Dio 全局单例，统一拦截器（token、错误处理、日志）
/// Widget 不得直接调用 Dio，全部走 Repository（规范第五条）
class DioClient {
  DioClient._internal();
  static final DioClient instance = DioClient._internal();

  late final Dio dio = _createDio();

  Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );
    _addInterceptors(dio);
    return dio;
  }

  void _addInterceptors(Dio dio) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          LoggerUtil.d('Request: ${options.method} ${options.uri}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          LoggerUtil.d(
              'Response: ${response.statusCode} ${response.requestOptions.uri}');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          LoggerUtil.e('DioError', e, e.stackTrace);
          return handler.next(e);
        },
      ),
    );
  }

  Future<BaseResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    required T Function(dynamic json) fromJsonT,
  }) async {
    final res = await dio.get(path, queryParameters: queryParameters);
    return BaseResponse.fromJson(res.data as Map<String, dynamic>, fromJsonT);
  }

  Future<BaseResponse<T>> post<T>(
    String path, {
    dynamic data,
    required T Function(dynamic json) fromJsonT,
  }) async {
    final res = await dio.post(path, data: data);
    return BaseResponse.fromJson(res.data as Map<String, dynamic>, fromJsonT);
  }
}

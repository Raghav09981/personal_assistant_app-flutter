import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../networking/api_response.dart';

enum RequestType { get, post, put, delete }

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 65),
    receiveTimeout: const Duration(seconds: 65),
    responseType: ResponseType.json,
  ));

  Future<ApiResponse<T>> request<T>({
    required String url,
    required RequestType requestType,
    Map<String, dynamic>? queryParams,
    dynamic data,
    Map<String, String>? headers,
    T Function(dynamic)? decoder,
  }) async {
    // Check connectivity first
    final connectivityResult = await Connectivity().checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      return ApiResponse.failure("No Network found", statusCode: 400);
    }

    // Clear and add logger
    _dio.interceptors.clear();
    _dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
      enabled: kDebugMode,
      filter: (options, args) {
        if (options.path.contains('/posts')) return false;
        return !args.isResponse || !args.hasUint8ListData;
      },
    ));

    try {
      // Use default headers if none provided
      final options = Options(headers: headers ?? {'Content-Type': 'application/json'});

      late Response response;

      // Perform request based on type
      switch (requestType) {
        case RequestType.get:
          response = await _dio.get(url, queryParameters: queryParams, options: options);
          break;
        case RequestType.post:
          response = await _dio.post(url, data: data, queryParameters: queryParams, options: options);
          break;
        case RequestType.put:
          response = await _dio.put(url, data: data, queryParameters: queryParams, options: options);
          break;
        case RequestType.delete:
          response = await _dio.delete(url, data: data, queryParameters: queryParams, options: options);
          break;
      }

      // Handle response according to your backend's JSON structure
      final responseData = response.data;

      if (responseData['statusCode'] == 200) {
        final decodedData = decoder != null ? decoder(responseData) : responseData['data'] as T;
        return ApiResponse.success(decodedData, statusCode: responseData['statusCode']);
      } else {
        return ApiResponse.failure(responseData['message'], statusCode: responseData['statusCode']);
      }
    } on SocketException {
      return ApiResponse.failure("No Internet Connection", statusCode: 0);
    } on DioException catch (e) {
      return ApiResponse.failure(_handleDioError(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.failure(e.toString());
    }
  }

  String _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return "Connection timed out";
      case DioExceptionType.sendTimeout:
        return "Send timed out";
      case DioExceptionType.receiveTimeout:
        return "Receive timed out";
      case DioExceptionType.badResponse:
        return "Server error: ${e.response?.statusCode}";
      case DioExceptionType.cancel:
        return "Request was cancelled";
      case DioExceptionType.unknown:
        if (e.error is SocketException) return "No Internet Connection";
        return "Unexpected error: ${e.message}";
      default:
        return "Unexpected error: ${e.message}";
    }
  }
}
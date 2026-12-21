import 'package:dio/dio.dart';

import '../models/product.dart';
import '../models/products_page.dart';

/// Why a request failed, so the UI can show the right message.
enum ApiErrorType { noConnection, timeout, server, unknown }

/// A readable error that widgets can show without knowing about dio.
class ApiException implements Exception {
  const ApiException(this.type, this.message);

  final ApiErrorType type;
  final String message;

  @override
  String toString() => message;
}

/// Every network call of the app lives here. Widgets never call dio.
class ProductService {
  ProductService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://dummyjson.com',
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );

  final Dio _dio;

  /// How many products one page holds.
  static const int pageSize = 4;

  /// Loads one page of a clothing category, e.g. `/products/category/tops`.
  Future<ProductsPage> fetchProducts({
    required String category,
    required int skip,
  }) async {
    try {
      final Response<Map<String, dynamic>> response =
          await _dio.get<Map<String, dynamic>>(
        '/products/category/$category',
        queryParameters: <String, dynamic>{
          'limit': pageSize,
          'skip': skip,
        },
      );
      return ProductsPage.fromJson(response.data ?? <String, dynamic>{});
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  /// Loads a single product, used when the details screen is opened by a link.
  Future<Product> fetchProduct(int id) async {
    try {
      final Response<Map<String, dynamic>> response =
          await _dio.get<Map<String, dynamic>>('/products/$id');
      return Product.fromJson(response.data ?? <String, dynamic>{});
    } on DioException catch (error) {
      throw _toApiException(error);
    }
  }

  ApiException _toApiException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
        return const ApiException(
          ApiErrorType.noConnection,
          'No internet connection. Check your network and try again.',
        );
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          ApiErrorType.timeout,
          'The server took too long to answer. Please try again.',
        );
      case DioExceptionType.badResponse:
        final int? status = error.response?.statusCode;
        return ApiException(
          ApiErrorType.server,
          'Server error${status == null ? '' : ' ($status)'}. Please try again later.',
        );
      default:
        // Cancelled requests, bad certificates and anything unexpected.
        return const ApiException(
          ApiErrorType.unknown,
          'Something went wrong. Please try again.',
        );
    }
  }
}

import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/features/collection/utils/collection_api_logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoryRepository {
  CategoryRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<List<CategorySummary>> getAllCategories({
    int storeId = 0,
    bool showHidden = false,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.getAllCategories,
        queryParameters: {
          'storeId': '$storeId',
          'showHidden': showHidden.toString(),
        },
      );
      final data = response.data;
      final list =
          data is List
              ? data
              : (data is Map<String, dynamic>)
              ? (data['items'] ?? data['Items'] ?? data['categories'])
              : null;
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(CategorySummary.fromJson)
            .toList();
      }
      throw const ApiException('Unexpected response for GetAllCategories');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to load categories');
    }
  }

  Future<Map<String, dynamic>> getCategoryRaw(int id) async {
    final path = ApiEndpoints.getCategory(id);
    CollectionApiLogger.logRequest(
      scope: 'PRODUCT_LIST_FALLBACK',
      method: 'GET',
      url: '${_dio.options.baseUrl}$path',
    );
    final startedAt = DateTime.now();
    try {
      final response = await _dio.get(path);
      CollectionApiLogger.logResponse(
        scope: 'PRODUCT_LIST_FALLBACK',
        status: response.statusCode,
        data: response.data,
        elapsed: DateTime.now().difference(startedAt),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) return data;
      throw const ApiException('Unexpected response for GetCategory');
    } on DioException catch (e) {
      CollectionApiLogger.logError(scope: 'PRODUCT_LIST_FALLBACK', error: e);
      throw _wrapDioError(e, fallback: 'Failed to load category');
    }
  }

  Future<List<CategorySummary>> getCategoriesByParent(
    int parentId, {
    bool showHidden = false,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.getCategoriesByParent(parentId),
        queryParameters: {'showHidden': showHidden.toString()},
      );
      final data = response.data;
      final list =
          data is List
              ? data
              : (data is Map<String, dynamic>)
              ? (data['items'] ?? data['Items'] ?? data['categories'])
              : null;
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(CategorySummary.fromJson)
            .toList();
      }
      throw const ApiException('Unexpected response for CategoriesByParent');
    } on DioException catch (e) {
      throw _wrapDioError(e, fallback: 'Failed to load categories by parent');
    }
  }

  Future<List<CategoryProduct>> getCategoryProducts(
    int categoryId, {
    int pageNumber = 1,
    int pageSize = 12,
    String viewMode = 'grid',
    int orderBy = 0,
  }) async {
    final path = ApiEndpoints.getCategoryProducts(categoryId);
    final query = {
      'PageNumber': '$pageNumber',
      'PageSize': '$pageSize',
      'ViewMode': viewMode,
      'OrderBy': '$orderBy',
    };
    final startedAt = DateTime.now();
    CollectionApiLogger.logRequest(
      scope: 'PRODUCT_LIST',
      method: 'GET',
      url: '${_dio.options.baseUrl}$path',
      query: query,
    );
    try {
      final response = await _dio.get(
        path,
        queryParameters: query,
      );
      CollectionApiLogger.logResponse(
        scope: 'PRODUCT_LIST',
        status: response.statusCode,
        data: response.data,
        elapsed: DateTime.now().difference(startedAt),
      );
      final data = response.data;
      List? list;
      if (data is Map<String, dynamic>) {
        final catalog =
            data['CatalogProductsModel'] as Map<String, dynamic>? ??
            data['catalogProductsModel'] as Map<String, dynamic>?;
        list =
            catalog?['Products'] ??
            catalog?['products'] ??
            data['items'] ??
            data['Items'] ??
            data['products'] ??
            data['Products'];
      } else if (data is List) {
        list = data;
      }
      if (list is List && list.isNotEmpty) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(CategoryProduct.fromJson)
            .toList();
      }
      // Fallback: some backends return products only via GetCategory/{id}
      // and expose them under CatalogProductsModel.Products.
      final category = await getCategoryRaw(categoryId);
      final catalog =
          category['CatalogProductsModel'] as Map<String, dynamic>? ??
          category['catalogProductsModel'] as Map<String, dynamic>?;
      final fallbackList = catalog?['Products'] ?? catalog?['products'];
      if (fallbackList is List && fallbackList.isNotEmpty) {
        return fallbackList
            .whereType<Map<String, dynamic>>()
            .map(CategoryProduct.fromJson)
            .toList();
      }
      return const <CategoryProduct>[];
    } on DioException catch (e) {
      CollectionApiLogger.logError(scope: 'PRODUCT_LIST', error: e);
      throw _wrapDioError(e, fallback: 'Failed to load category products');
    }
  }

  ApiException _wrapDioError(DioException e, {required String fallback}) {
    final status = e.response?.statusCode;
    final message = e.message ?? fallback;
    return ApiException(message, statusCode: status);
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(ref),
);

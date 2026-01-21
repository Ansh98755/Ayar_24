import 'package:ayar_app/core/network/api_endpoints.dart';
import 'package:ayar_app/core/network/api_exception.dart';
import 'package:ayar_app/core/network/dio_client.dart';
import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class QuickBuyItem {
  const QuickBuyItem({
    required this.categoryId,
    required this.label,
    required this.brand,
    required this.thumbnailUrl,
    required this.products,
  });

  final int categoryId;
  final String label;
  final String brand;
  final String thumbnailUrl;
  final List<CategoryProduct> products;
}

class HomeRepository {
  HomeRepository(this._ref);

  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  /// Loads quick-buy categories and maps them into [QuickBuyItem]s.
  Future<List<QuickBuyItem>> getQuickBuyItems() async {
    try {
      final response = await _dio.get(ApiEndpoints.quickBuyCategories);
      final data = response.data;
      if (data is! List) {
        throw const ApiException('Unexpected response for QuickBuyCategories');
      }

      final items = <QuickBuyItem>[];
      for (final entry in data.whereType<Map<String, dynamic>>()) {
        final rawId = entry['Id'] ?? entry['id'];
        final categoryId = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;

        final picture =
            entry['PictureModel'] as Map<String, dynamic>? ??
            entry['pictureModel'] as Map<String, dynamic>? ??
            const <String, dynamic>{};
        final thumbnailUrl =
            picture['ImageUrl'] as String? ??
            picture['imageUrl'] as String? ??
            '';

        final rawName =
            entry['Name'] as String? ?? entry['name'] as String? ?? '';
        final label = _normalizeLabel(rawName);

        String brand = '';
        final products = <CategoryProduct>[];

        final featured = entry['FeaturedProducts'] ?? entry['featuredProducts'];
        if (featured is List && featured.isNotEmpty) {
          for (final p in featured) {
            if (p is Map<String, dynamic>) {
              if (brand.isEmpty) {
                // Prefer product name or fall back to category name
                brand =
                    (p['Name'] as String?) ??
                    (p['name'] as String?) ??
                    (p['CategoryName'] as String?) ??
                    (p['categoryName'] as String?) ??
                    '';
              }
              products.add(CategoryProduct.fromJson(p));
            }
          }
        }

        items.add(
          QuickBuyItem(
            categoryId: categoryId,
            label: label,
            brand: brand,
            thumbnailUrl: thumbnailUrl,
            products: products,
          ),
        );
      }
      return items;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final message = e.message ?? 'Failed to load quick buy categories';
      throw ApiException(message, statusCode: status);
    }
  }

  String _normalizeLabel(String raw) {
    if (raw.toLowerCase().contains('gram')) {
      final parts = raw.split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        final weight = parts[0];
        return '$weight gm';
      }
    }
    return raw;
  }
}

final homeRepositoryProvider = Provider<HomeRepository>(
  (ref) => HomeRepository(ref),
);

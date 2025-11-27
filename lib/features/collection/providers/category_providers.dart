import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/features/collection/repository/category_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final rootCategoriesProvider = FutureProvider<List<CategorySummary>>((
  ref,
) async {
  final repo = ref.read(categoryRepositoryProvider);
  // Using "categories by parent 0" to get the root collections.
  return repo.getCategoriesByParent(0, showHidden: false);
});

final categoryProductsProvider =
    FutureProvider.family<List<CategoryProduct>, int>((ref, categoryId) async {
      final repo = ref.read(categoryRepositoryProvider);
      return repo.getCategoryProducts(categoryId);
    });

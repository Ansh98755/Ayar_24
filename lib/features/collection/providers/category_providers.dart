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

/// Provider to track the selected category in the collection tab.
/// When a category is selected, the products screen is shown within the tab.
/// When null, the category grid is shown.
final selectedCollectionCategoryProvider =
    StateProvider<CategorySummary?>((ref) => null);

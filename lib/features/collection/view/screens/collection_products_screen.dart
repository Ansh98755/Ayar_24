import 'package:ayar_app/features/collection/data/collection_static_data.dart';
import 'package:ayar_app/features/collection/view/screens/product_details_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_product_card.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_section_scaffold.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class CollectionProductsScreen extends StatelessWidget {
  const CollectionProductsScreen({super.key, required this.category});

  final CollectionCategory category;

  @override
  Widget build(BuildContext context) {
    return CollectionSectionScaffold(
      title: category.name,
      child: Column(
        children: [
          _SearchBar(),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.72,
              ),
              itemCount: category.products.length,
              itemBuilder: (context, index) {
                final product = category.products[index];
                return CollectionProductCard(
                  product: product,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProductDetailsScreen(product: product),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          const Icon(Icons.arrow_back_ios_new, color: Colors.white70, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text('Search <Collection Name>', style: AyarTheme.hint),
          ),
          const Icon(Icons.tune, color: Colors.white70),
          const SizedBox(width: 12),
          const Icon(Icons.shopping_cart_outlined, color: Colors.white70),
        ],
      ),
    );
  }
}

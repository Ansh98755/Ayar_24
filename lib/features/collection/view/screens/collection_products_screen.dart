import 'package:ayar_app/features/collection/data/collection_static_data.dart';
import 'package:ayar_app/features/collection/view/screens/product_details_screen.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_product_card.dart';
import 'package:ayar_app/features/collection/view/widgets/collection_section_scaffold.dart';
import 'package:ayar_app/widgets/sub_app_bar.dart';
import 'package:flutter/material.dart';

class CollectionProductsScreen extends StatelessWidget {
  const CollectionProductsScreen({super.key, required this.category});

  final CollectionCategory category;

  @override
  Widget build(BuildContext context) {
    return CollectionSectionScaffold(
      title: category.name,
      child: Column(
        children: [
          const SubAppBar(
            searchPlaceholder: 'Search <Collection Name>',
            showFilter: true,
            showCart: true,
          ),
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

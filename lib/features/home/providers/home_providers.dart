import 'package:ayar_app/features/home/repository/home_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final quickBuyItemsProvider = FutureProvider<List<QuickBuyItem>>((ref) async {
  final repo = ref.read(homeRepositoryProvider);
  return repo.getQuickBuyItems();
});

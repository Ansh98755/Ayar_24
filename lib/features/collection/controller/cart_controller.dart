import 'package:ayar_app/features/collection/model/category_models.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class CartItem {
  CartItem({required this.product, this.quantity = 1});

  final CategoryProduct product;
  int quantity;

  double get total => product.price * quantity;
}

class CartController extends ChangeNotifier {
  final Map<int, CartItem> _items = <int, CartItem>{};

  List<CartItem> get items => _items.values.toList(growable: false);

  double get subtotal => _items.values.fold(0, (sum, item) => sum + item.total);

  int get totalItems =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => _items.isEmpty;

  void add(CategoryProduct product, {int quantity = 1}) {
    final existing = _items[product.id];
    if (existing != null) {
      existing.quantity += quantity;
    } else {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    }
    notifyListeners();
  }

  void increment(CategoryProduct product) {
    final item = _items[product.id];
    if (item == null) return;
    item.quantity++;
    notifyListeners();
  }

  void decrement(CategoryProduct product) {
    final item = _items[product.id];
    if (item == null) return;
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(product.id);
    }
    notifyListeners();
  }

  void remove(CategoryProduct product) {
    _items.remove(product.id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

final CartController cartController = CartController();

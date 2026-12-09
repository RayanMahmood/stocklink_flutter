import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  List<CartItem> get items => List.unmodifiable(_items);
  int get count => _items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => _items.fold(0, (sum, item) => sum + item.subtotal);
  bool get isEmpty => _items.isEmpty;

  void add(Product product, {int quantity = 1}) {
    final minimum = product.minimumQuantity < 1 ? 1 : product.minimumQuantity;
    if (product.stock < minimum) {
      remove(product.id);
      return;
    }
    if (quantity <= 0) return;
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      final newQty =
          (_items[index].quantity + quantity).clamp(minimum, product.stock);
      _items[index] = CartItem(product: product, quantity: newQty);
    } else {
      final clampedQty = quantity.clamp(minimum, product.stock);
      _items.add(CartItem(product: product, quantity: clampedQty));
    }
    notifyListeners();
  }

  void setQuantity(String productId, int quantity) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;
    if (quantity <= 0) {
      _items.removeAt(index);
    } else {
      final product = _items[index].product;
      final minimum = product.minimumQuantity < 1 ? 1 : product.minimumQuantity;
      _items[index].quantity = quantity.clamp(minimum, product.stock);
    }
    notifyListeners();
  }

  void remove(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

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
    final initialQty = quantity < product.minimumQuantity ? product.minimumQuantity : quantity;
    final maxStock = product.stock > 0 ? product.stock : 99999;
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      final newQty = (_items[index].quantity + quantity).clamp(product.minimumQuantity, maxStock);
      _items[index].quantity = newQty;
    } else {
      final clampedQty = initialQty.clamp(product.minimumQuantity, maxStock);
      _items.add(CartItem(
          product: product, quantity: clampedQty));
    }
    notifyListeners();
  }

  void setQuantity(String productId, int quantity) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index < 0) return;
    if (quantity <= 0) {
      _items.removeAt(index);
    } else {
      _items[index].quantity = quantity.clamp(1, _items[index].product.stock);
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

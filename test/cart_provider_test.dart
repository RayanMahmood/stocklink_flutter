import 'package:flutter_test/flutter_test.dart';
import 'package:stocklink/models/product.dart';
import 'package:stocklink/providers/cart_provider.dart';

void main() {
  test('cart enforces stock and minimum on adds and quantity edits', () {
    final cart = CartProvider();
    Product product(int stock) => Product(
          id: 'item',
          price: 5,
          description: '',
          stock: stock,
          minimumQuantity: 3,
        );
    cart.add(product(0));
    expect(cart.isEmpty, isTrue);
    cart.add(product(2));
    expect(cart.isEmpty, isTrue);
    cart.add(product(8));
    expect(cart.count, 3);
    cart.setQuantity('item', 1);
    expect(cart.count, 3);
    cart.add(product(5), quantity: 10);
    expect(cart.count, 5);
    cart.setQuantity('item', 9);
    expect(cart.count, 5);
    cart.setQuantity('item', 0);
    expect(cart.isEmpty, isTrue);
  });
}

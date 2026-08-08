import 'package:flutter/foundation.dart';
import '../data/models/cart_item_model.dart';
import '../data/models/product_model.dart';
import '../data/repositories/cart_repository.dart';

/// Owns the shopping cart end-to-end: in-memory state for the UI, and
/// persistence to disk so the cart survives an app restart. Every
/// mutation updates memory first (instant UI feedback) then writes
/// through to storage.
class CartProvider extends ChangeNotifier {
  final CartRepository _repository;

  CartProvider({CartRepository? repository})
      : _repository = repository ?? CartRepository();

  List<CartItem> _items = [];
  bool _isLoading = true;

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  bool get isEmpty => _items.isEmpty;

  int get totalItemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => _items.fold(0.0, (sum, item) => sum + item.subtotal);

  int quantityOf(int productId) {
    final match = _items.where((i) => i.product.id == productId);
    return match.isEmpty ? 0 : match.first.quantity;
  }

  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();
    try {
      _items = await _repository.loadCart();
    } catch (_) {
      _items = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addProduct(Product product, {int quantity = 1}) async {
    final index = _items.indexWhere((i) => i.product.id == product.id);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + quantity,
      );
    } else {
      _items.add(CartItem(product: product, quantity: quantity));
    }
    notifyListeners();
    await _persist();
  }

  Future<void> incrementQuantity(int productId) async {
    final index = _items.indexWhere((i) => i.product.id == productId);
    if (index < 0) return;
    _items[index] = _items[index].copyWith(quantity: _items[index].quantity + 1);
    notifyListeners();
    await _persist();
  }

  Future<void> decrementQuantity(int productId) async {
    final index = _items.indexWhere((i) => i.product.id == productId);
    if (index < 0) return;

    final currentQty = _items[index].quantity;
    if (currentQty <= 1) {
      _items.removeAt(index);
    } else {
      _items[index] = _items[index].copyWith(quantity: currentQty - 1);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> removeProduct(int productId) async {
    _items.removeWhere((i) => i.product.id == productId);
    notifyListeners();
    await _persist();
  }

  Future<void> clearCart() async {
    _items = [];
    notifyListeners();
    await _repository.clearCart();
  }

  Future<void> _persist() => _repository.saveCart(_items);
}

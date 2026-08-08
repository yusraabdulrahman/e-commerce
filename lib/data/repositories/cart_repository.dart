import '../models/cart_item_model.dart';
import '../services/storage_service.dart';

/// Cart persistence lives entirely on-device — the Fake Store API's cart
/// endpoints are mock/non-persistent, so a local source of truth is the
/// only way to satisfy "cart survives an app restart".
class CartRepository {
  final StorageService _storage;

  CartRepository({StorageService? storage}) : _storage = storage ?? StorageService();

  Future<List<CartItem>> loadCart() async {
    final raw = await _storage.loadCartRaw();
    return raw.map(CartItem.fromJson).toList();
  }

  Future<void> saveCart(List<CartItem> items) async {
    final raw = items.map((e) => e.toJson()).toList();
    await _storage.saveCartRaw(raw);
  }

  Future<void> clearCart() => _storage.clearCart();
}

import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../utilities/common_utilities.dart';

class CartViewModel with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  List<Map<String, dynamic>> _cartItems = [];
  int _cartItemCount = 0;
  double _totalPrice = 0.0;
  bool _isLoading = false;

  List<Map<String, dynamic>> get cartItems => _cartItems;
  int get cartItemCount => _cartItemCount;
  double get totalPrice => _totalPrice;
  bool get isLoading => _isLoading;

  // Load cart items from database
  Future<void> loadCartItems() async {
    CommonUtilities.printMsg("🔄 CartViewModel: Loading cart items...");
    _isLoading = true;
    notifyListeners();

    try {
      _cartItems = await _dbHelper.getCartItems();
      _cartItemCount = await _dbHelper.getCartItemCount();
      _totalPrice = await _dbHelper.getTotalPrice();
      CommonUtilities.printMsg(
          "✅ Cart loaded: ${_cartItems.length} unique items, $_cartItemCount total quantity");
      CommonUtilities.printMsg("📦 Cart items: $_cartItems");
    } catch (e) {
      CommonUtilities.printMsg("❌ Error loading cart: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add item to cart
  Future<void> addToCart({
    required int productId,
    required String title,
    required double price,
    String? image,
  }) async {
    CommonUtilities.printMsg(
        "➕ CartViewModel: Adding to cart - ID: $productId, Title: $title, Price: $price");

    try {
      Map<String, dynamic> cartItem = {
        'product_id': productId,
        'title': title,
        'price': price,
        'quantity': 1,
        'image': image,
      };

      CommonUtilities.printMsg("💾 Inserting item into database...");
      int result = await _dbHelper.insertCartItem(cartItem);
      CommonUtilities.printMsg("💾 Database insert result: $result");

      CommonUtilities.printMsg("🔄 Reloading cart items after insert...");
      await loadCartItems(); // Reload cart data
      CommonUtilities.printMsg(
          "✅ Added to cart: $title - Cart now has ${_cartItems.length} items");
    } catch (e) {
      CommonUtilities.printMsg("❌ Error adding to cart: $e");
      rethrow; // Rethrow to let UI know there was an error
    }
  }

  // Update item quantity
  Future<void> updateQuantity(int productId, int quantity) async {
    try {
      await _dbHelper.updateCartItemQuantity(productId, quantity);
      await loadCartItems();
      CommonUtilities.printMsg(
          "Updated quantity for product $productId to $quantity");
    } catch (e) {
      CommonUtilities.printMsg("Error updating quantity: $e");
    }
  }

  // Remove item from cart
  Future<void> removeFromCart(int productId) async {
    try {
      await _dbHelper.deleteCartItem(productId);
      await loadCartItems();
      CommonUtilities.printMsg("Removed product $productId from cart");
    } catch (e) {
      CommonUtilities.printMsg("Error removing from cart: $e");
    }
  }

  // Clear entire cart
  Future<void> clearCart() async {
    try {
      await _dbHelper.clearCart();
      await loadCartItems();
      CommonUtilities.printMsg("Cart cleared");
    } catch (e) {
      CommonUtilities.printMsg("Error clearing cart: $e");
    }
  }

  // Get cart item count (for badge)
  Future<void> refreshCartCount() async {
    try {
      _cartItemCount = await _dbHelper.getCartItemCount();
      notifyListeners();
    } catch (e) {
      CommonUtilities.printMsg("Error refreshing cart count: $e");
    }
  }
}

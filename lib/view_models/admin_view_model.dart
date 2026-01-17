import 'package:flutter/material.dart';
import 'package:flutter_mvvm_providers_sample/models/product_model.dart';
import 'package:flutter_mvvm_providers_sample/view_models/product_view_model.dart';

class AdminViewModel with ChangeNotifier {
  final ProductViewModel productViewModel;

  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AdminViewModel({required this.productViewModel});

  // Create new product
  Future<bool> createProduct({
    required String title,
    required double price,
    required String description,
    required String category,
    required String image,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Validate inputs
      if (title.trim().isEmpty) {
        _errorMessage = 'Title is required';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (price <= 0) {
        _errorMessage = 'Price must be greater than 0';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (category.trim().isEmpty) {
        _errorMessage = 'Category is required';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Get next available ID
      final newId = productViewModel.getNextProductId();

      // Create new product
      final newProduct = Product(
        id: newId,
        title: title.trim(),
        price: price,
        description: description.trim(),
        category: category.trim().toLowerCase(),
        image: image.trim().isNotEmpty
            ? image.trim()
            : 'https://via.placeholder.com/300',
        rating: Rating(rate: 0.0, count: 0),
      );

      // Add to product list
      productViewModel.addProduct(newProduct);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create product: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update existing product
  Future<bool> updateProduct({
    required int id,
    required String title,
    required double price,
    required String description,
    required String category,
    required String image,
    Rating? rating,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Validate inputs
      if (title.trim().isEmpty) {
        _errorMessage = 'Title is required';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (price <= 0) {
        _errorMessage = 'Price must be greater than 0';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (category.trim().isEmpty) {
        _errorMessage = 'Category is required';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Create updated product
      final updatedProduct = Product(
        id: id,
        title: title.trim(),
        price: price,
        description: description.trim(),
        category: category.trim().toLowerCase(),
        image: image.trim().isNotEmpty
            ? image.trim()
            : 'https://via.placeholder.com/300',
        rating: rating ?? Rating(rate: 0.0, count: 0),
      );

      // Update in product list
      productViewModel.updateProductById(id, updatedProduct);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update product: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Delete product
  Future<bool> deleteProduct(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      productViewModel.deleteProductById(id);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete product: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Clear any error messages
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

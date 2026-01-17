import 'package:flutter/material.dart';
import 'package:flutter_mvvm_providers_sample/models/product_model.dart';
import 'package:flutter_mvvm_providers_sample/network_service/apis.dart';
import '../network_service/base_api_service.dart';
import '../network_service/network_api_service.dart';
import '../network_service/response/api_response.dart';
import '../utilities/common_utilities.dart';

class ProductViewModel with ChangeNotifier {
  ApiResponse<Product> productsData = ApiResponse.none();
  final BaseApiService _apiService = NetworkApiService();

  // Search and Filter properties
  String _searchQuery = '';
  String _selectedCategory = 'All';

  // Getters
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;

  // Get filtered products based on search query and category
  List<Product> get filteredProducts {
    if (productsData.data == null) return [];

    List<Product> products = productsData.data!;

    // Apply category filter
    if (_selectedCategory != 'All') {
      products = products
          .where((product) =>
              product.category?.toLowerCase() ==
              _selectedCategory.toLowerCase())
          .toList();
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      products = products
          .where((product) =>
              product.title
                  ?.toLowerCase()
                  .contains(_searchQuery.toLowerCase()) ??
              false)
          .toList();
    }

    return products;
  }

  // Get unique categories from products
  List<String> get availableCategories {
    if (productsData.data == null) return ['All'];

    Set<String> categories = {'All'};
    for (var product in productsData.data!) {
      if (product.category != null) {
        categories.add(product.category!);
      }
    }
    return categories.toList();
  }

  // Setters with notifyListeners
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void _setProductsResponse(ApiResponse<Product> response) {
    CommonUtilities.printMsg("setProductsResponse :: $response");
    productsData = response;
    notifyListeners();
  }

  Future<ApiResponse<Product>> wsProductsData() async {
    _setProductsResponse(ApiResponse.loading());
    try {
      dynamic response = await _apiService.getResponse(Apis.getAllProducts);

      CommonUtilities.printMsg("setProductsResponse :: RES:-- $response");
      final jsonData = response
          .map<Product>((product) => Product.fromJSON(product))
          .toList();

      // Add some additional mock products to make the catalog larger
      List<Product> enhancedProducts = List.from(jsonData);

      // Add more electronics
      enhancedProducts.addAll([
        Product(
          id: 101,
          title: 'Wireless Gaming Mouse',
          price: 49.99,
          description:
              'High-precision wireless gaming mouse with RGB lighting and programmable buttons',
          image: 'https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_.jpg',
          category: 'electronics',
          rating: Rating(rate: 4.5, count: 156),
        ),
        Product(
          id: 102,
          title: 'Mechanical Keyboard RGB',
          price: 89.99,
          description:
              'Mechanical gaming keyboard with customizable RGB backlighting',
          image: 'https://fakestoreapi.com/img/61IBBVJvSDL._AC_SY879_.jpg',
          category: 'electronics',
          rating: Rating(rate: 4.7, count: 203),
        ),
        Product(
          id: 103,
          title: 'Wireless Earbuds Pro',
          price: 129.99,
          description:
              'Premium wireless earbuds with active noise cancellation',
          image:
              'https://fakestoreapi.com/img/51UDEzMJVpL._AC_UL640_QL65_ML3_.jpg',
          category: 'electronics',
          rating: Rating(rate: 4.6, count: 445),
        ),
        Product(
          id: 104,
          title: 'Smart Watch Series 5',
          price: 299.99,
          description:
              'Advanced smartwatch with health monitoring and fitness tracking',
          image:
              'https://fakestoreapi.com/img/71-3HjGNDUL._AC_SY879._SX._UX._SY._UY_.jpg',
          category: 'electronics',
          rating: Rating(rate: 4.8, count: 892),
        ),
      ]);

      // Add more jewelry
      enhancedProducts.addAll([
        Product(
          id: 105,
          title: 'Diamond Stud Earrings',
          price: 199.99,
          description: 'Elegant diamond stud earrings in 14k white gold',
          image:
              'https://fakestoreapi.com/img/71pWzhdJNwL._AC_UL640_QL65_ML3_.jpg',
          category: 'jewelery',
          rating: Rating(rate: 4.9, count: 178),
        ),
        Product(
          id: 106,
          title: 'Pearl Necklace Set',
          price: 149.99,
          description:
              'Classic freshwater pearl necklace with matching earrings',
          image:
              'https://fakestoreapi.com/img/61sbMiUnoGL._AC_UL640_QL65_ML3_.jpg',
          category: 'jewelery',
          rating: Rating(rate: 4.7, count: 234),
        ),
      ]);

      // Add more men's clothing
      enhancedProducts.addAll([
        Product(
          id: 107,
          title: 'Classic Denim Jacket',
          price: 79.99,
          description: 'Timeless denim jacket with vintage wash',
          image: 'https://fakestoreapi.com/img/71li-ujtlUL._AC_UX679_.jpg',
          category: "men's clothing",
          rating: Rating(rate: 4.5, count: 312),
        ),
        Product(
          id: 108,
          title: 'Casual Cotton T-Shirt Pack',
          price: 34.99,
          description: 'Pack of 3 premium cotton t-shirts in assorted colors',
          image:
              'https://fakestoreapi.com/img/71-3HjGNDUL._AC_SY879._SX._UX._SY._UY_.jpg',
          category: "men's clothing",
          rating: Rating(rate: 4.3, count: 567),
        ),
        Product(
          id: 109,
          title: 'Slim Fit Chinos',
          price: 59.99,
          description: 'Modern slim-fit chino pants in versatile colors',
          image: 'https://fakestoreapi.com/img/71YXzeOuslL._AC_UY879_.jpg',
          category: "men's clothing",
          rating: Rating(rate: 4.4, count: 423),
        ),
      ]);

      // Add more women's clothing
      enhancedProducts.addAll([
        Product(
          id: 110,
          title: 'Floral Summer Dress',
          price: 69.99,
          description: 'Lightweight floral print dress perfect for summer',
          image: 'https://fakestoreapi.com/img/51Y5NI-I5jL._AC_UX679_.jpg',
          category: "women's clothing",
          rating: Rating(rate: 4.6, count: 389),
        ),
        Product(
          id: 111,
          title: 'Knit Cardigan Sweater',
          price: 54.99,
          description: 'Cozy knit cardigan in soft pastel colors',
          image: 'https://fakestoreapi.com/img/71HblAHs5xL._AC_UY879_-2.jpg',
          category: "women's clothing",
          rating: Rating(rate: 4.5, count: 278),
        ),
        Product(
          id: 112,
          title: 'High-Waist Jeans',
          price: 64.99,
          description: 'Trendy high-waist skinny jeans with stretch',
          image:
              'https://fakestoreapi.com/img/71YAIFU48IL._AC_UL640_QL65_ML3_.jpg',
          category: "women's clothing",
          rating: Rating(rate: 4.7, count: 512),
        ),
      ]);

      _setProductsResponse(ApiResponse.success(enhancedProducts));

      return ApiResponse.success(enhancedProducts);
    } catch (e) {
      _setProductsResponse(ApiResponse.error(e.toString()));
      rethrow;
    }
  }

  // Admin CRUD Operations
  // Add new product
  void addProduct(Product product) {
    if (productsData.data != null) {
      productsData.data!.add(product);
      notifyListeners();
    }
  }

  // Update existing product
  void updateProductById(int id, Product updatedProduct) {
    if (productsData.data != null) {
      final index = productsData.data!.indexWhere((p) => p.id == id);
      if (index != -1) {
        productsData.data![index] = updatedProduct;
        notifyListeners();
      }
    }
  }

  // Delete product
  void deleteProductById(int id) {
    if (productsData.data != null) {
      productsData.data!.removeWhere((p) => p.id == id);
      notifyListeners();
    }
  }

  // Get next available ID for new products
  int getNextProductId() {
    if (productsData.data == null || productsData.data!.isEmpty) {
      return 1;
    }
    final maxId = productsData.data!
        .map((p) => p.id ?? 0)
        .reduce((a, b) => a > b ? a : b);
    return maxId + 1;
  }
}

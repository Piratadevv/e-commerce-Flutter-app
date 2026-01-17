import 'package:flutter/material.dart';
import 'package:flutter_mvvm_providers_sample/list_items/product_item_card.dart';
import 'package:flutter_mvvm_providers_sample/network_service/response/status.dart';
import 'package:flutter_mvvm_providers_sample/screens/cart_screen.dart';
import 'package:flutter_mvvm_providers_sample/screens/login_screen.dart';
import 'package:flutter_mvvm_providers_sample/screens/admin_dashboard_screen.dart';
import 'package:flutter_mvvm_providers_sample/utilities/common_utilities.dart';
import 'package:flutter_mvvm_providers_sample/view_models/auth_view_model.dart';
import 'package:flutter_mvvm_providers_sample/view_models/cart_view_model.dart';
import 'package:flutter_mvvm_providers_sample/view_models/product_view_model.dart';
import 'package:flutter_mvvm_providers_sample/widgets/category_filter_chip.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../utilities/constants.dart';
import '../widgets/loading.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ProductViewModel _productViewModel = ProductViewModel();
  CartViewModel _cartViewModel = CartViewModel();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _productViewModel.wsProductsData();
    _cartViewModel.loadCartItems();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ProductViewModel>(
          create: (BuildContext context) => _productViewModel,
        ),
        ChangeNotifierProvider<CartViewModel>(
          create: (BuildContext context) => _cartViewModel,
        ),
      ],
      child: Scaffold(
        backgroundColor: kBackgroundColor,
        appBar: AppBar(
          title: const Text(
            'Mercato',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              fontFamily: 'serif',
            ),
          ),
          backgroundColor: kNavyBlue,
          elevation: 0,
          actions: [
            // Admin Dashboard Button (only visible to admins)
            if (AuthViewModel.isAdmin())
              IconButton(
                icon:
                    const Icon(Icons.admin_panel_settings, color: Colors.white),
                tooltip: 'Admin Dashboard',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdminDashboardScreen(),
                    ),
                  );
                },
              ),
            // Logout Button
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              tooltip: 'Logout',
              onPressed: () async {
                final authViewModel = AuthViewModel();
                await authViewModel.logout();

                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
                }
              },
            ),
            // Cart Icon with Badge
            Consumer<CartViewModel>(
              builder: (context, cartViewModel, child) {
                return Stack(
                  children: [
                    IconButton(
                      icon:
                          const Icon(Icons.shopping_cart, color: Colors.white),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChangeNotifierProvider.value(
                              value: _cartViewModel,
                              child: const CartScreen(),
                            ),
                          ),
                        );
                      },
                    ),
                    if (cartViewModel.cartItemCount > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: kGoldAccent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            '${cartViewModel.cartItemCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
        body: SafeArea(
          child: Consumer<ProductViewModel>(
            builder: (context, viewModel, widget) {
              switch (viewModel.productsData.status) {
                case Status.LOADING:
                  CommonUtilities.printMsg("ProductsList :: LOADING");
                  return const Loading();
                case Status.ERROR:
                  CommonUtilities.printMsg("ProductsList :: ERROR" +
                      viewModel.productsData.message.toString());
                  return Center(
                    child: Text(
                      "No Products found!",
                      style: kNormalTextStyle(
                          18.0, kPrimaryTextColor, "Inter", false),
                    ),
                  );
                case Status.SUCCESS:
                  CommonUtilities.printMsg("ProductsList :: COMPLETED");
                  if (viewModel.productsData.data!.isEmpty) {
                    return Center(
                      child: Text(
                        "No Products found!",
                        style: kNormalTextStyle(
                            18.0, kPrimaryTextColor, "Inter", false),
                      ),
                    );
                  } else {
                    return Column(
                      children: [
                        // Search Bar
                        _buildSearchBar(viewModel),

                        // Category Filters
                        _buildCategoryFilters(viewModel),

                        // Products Grid
                        Expanded(
                          child: viewModel.filteredProducts.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.search_off,
                                        size: 64,
                                        color: Colors.grey.shade400,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        "No products match your search",
                                        style: kNormalTextStyle(
                                            16.0,
                                            Colors.grey.shade600,
                                            "Inter",
                                            false),
                                      ),
                                    ],
                                  ),
                                )
                              : productsGridView(viewModel.filteredProducts),
                        ),
                      ],
                    );
                  }
                default:
              }
              return const Loading();
            },
          ),
        ),
      ),
    );
  }

  // Search Bar Widget
  Widget _buildSearchBar(ProductViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          viewModel.setSearchQuery(value);
        },
        decoration: InputDecoration(
          hintText: 'Search products...',
          hintStyle:
              TextStyle(color: Colors.grey.shade500, fontFamily: 'Inter'),
          prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: Colors.grey.shade600),
                  onPressed: () {
                    _searchController.clear();
                    viewModel.setSearchQuery('');
                  },
                )
              : Icon(Icons.tune, color: Colors.grey.shade600),
          filled: true,
          fillColor: kBackgroundColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  // Category Filters Widget
  Widget _buildCategoryFilters(ProductViewModel viewModel) {
    return Container(
      height: 50,
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: viewModel.availableCategories.length,
        itemBuilder: (context, index) {
          String category = viewModel.availableCategories[index];
          bool isSelected = viewModel.selectedCategory == category;

          return CategoryFilterChip(
            label:
                category == 'All' ? category : _capitalizeFirstLetter(category),
            isSelected: isSelected,
            onTap: () {
              viewModel.setSelectedCategory(category);
            },
          );
        },
      ),
    );
  }

  // Helper to capitalize category names
  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  Widget productsGridView(List<Product> productsList) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200, // Responsive - adjusts based on screen width
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.68, // Slightly taller cards
        ),
        itemCount: productsList.length,
        itemBuilder: (context, index) {
          return ProductItemCard(product: productsList[index]);
        },
      ),
    );
  }
}

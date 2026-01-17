import 'package:flutter/material.dart';
import 'package:flutter_mvvm_providers_sample/screens/shipping_screen.dart';
import 'package:flutter_mvvm_providers_sample/view_models/cart_view_model.dart';
import 'package:provider/provider.dart';
import '../utilities/constants.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    // Load cart items when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print("🛒 CartScreen: initState - Loading cart items...");
      final cartViewModel = Provider.of<CartViewModel>(context, listen: false);
      print(
          "🛒 CartScreen: CartViewModel instance - ${cartViewModel.hashCode}");
      cartViewModel.loadCartItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Cart',
          style: kNormalTextStyle(20.0, Colors.white, "Inter", true),
        ),
        backgroundColor: kPrimaryColor,
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Consumer<CartViewModel>(
            builder: (context, cartViewModel, child) {
              if (cartViewModel.cartItems.isEmpty)
                return const SizedBox.shrink();
              return TextButton(
                onPressed: () {
                  // Show confirmation dialog
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Clear Cart'),
                      content: const Text(
                          'Are you sure you want to clear your cart?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            cartViewModel.clearCart();
                            Navigator.pop(context);
                          },
                          child: const Text('Clear',
                              style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text(
                  'Clear All',
                  style: TextStyle(color: Colors.white),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<CartViewModel>(
        builder: (context, cartViewModel, child) {
          if (cartViewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (cartViewModel.cartItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 100,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Your cart is empty',
                    style: kNormalTextStyle(
                        18.0, kPrimaryTextColor, "Inter", false),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                    ),
                    child: const Text('Continue Shopping',
                        style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(10),
                  itemCount: cartViewModel.cartItems.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final item = cartViewModel.cartItems[index];
                    return Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            // Product Image
                            if (item['image'] != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  item['image'],
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 60,
                                      height: 60,
                                      color: Colors.grey[200],
                                      child:
                                          const Icon(Icons.image_not_supported),
                                    );
                                  },
                                ),
                              ),
                            const SizedBox(width: 12),

                            // Product Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['title'],
                                    style: kNormalTextStyle(
                                        16.0, kPrimaryTextColor, "Inter", true),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$${(item['price'] as num).toStringAsFixed(2)}',
                                    style: kNormalTextStyle(
                                        16.0, kPrimaryColor, "Inter", true),
                                  ),
                                ],
                              ),
                            ),

                            // Quantity Controls
                            Column(
                              children: [
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                          Icons.remove_circle_outline),
                                      onPressed: () {
                                        int currentQty =
                                            item['quantity'] as int;
                                        if (currentQty > 1) {
                                          cartViewModel.updateQuantity(
                                            item['product_id'],
                                            currentQty - 1,
                                          );
                                        } else {
                                          cartViewModel.removeFromCart(
                                              item['product_id']);
                                        }
                                      },
                                      color: kPrimaryColor,
                                    ),
                                    Text(
                                      '${item['quantity']}',
                                      style: kNormalTextStyle(16.0,
                                          kPrimaryTextColor, "Inter", true),
                                    ),
                                    IconButton(
                                      icon:
                                          const Icon(Icons.add_circle_outline),
                                      onPressed: () {
                                        int currentQty =
                                            item['quantity'] as int;
                                        cartViewModel.updateQuantity(
                                          item['product_id'],
                                          currentQty + 1,
                                        );
                                      },
                                      color: kPrimaryColor,
                                    ),
                                  ],
                                ),
                                TextButton.icon(
                                  onPressed: () {
                                    cartViewModel
                                        .removeFromCart(item['product_id']);
                                  },
                                  icon: const Icon(Icons.delete,
                                      size: 16, color: Colors.red),
                                  label: const Text('Remove',
                                      style: TextStyle(
                                          color: Colors.red, fontSize: 12)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Total Price Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total:',
                          style: kNormalTextStyle(
                              20.0, kPrimaryTextColor, "Inter", true),
                        ),
                        Text(
                          '\$${cartViewModel.totalPrice.toStringAsFixed(2)}',
                          style: kNormalTextStyle(
                              24.0, kPrimaryColor, "Inter", true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          // Navigate to Shipping Screen
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ChangeNotifierProvider.value(
                                value: cartViewModel,
                                child: const ShippingScreen(),
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'Continue to Shipping',
                          style: kNormalTextStyle(
                              18.0, Colors.white, "Inter", true),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

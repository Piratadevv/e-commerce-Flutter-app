import 'package:flutter/material.dart';
import 'package:flutter_mvvm_providers_sample/models/product_model.dart';
import 'package:flutter_mvvm_providers_sample/screens/product_detail_screen.dart';
import 'package:flutter_mvvm_providers_sample/view_models/cart_view_model.dart';
import 'package:provider/provider.dart';
import '../utilities/constants.dart';

class ProductItemCard extends StatelessWidget {
  final Product product;

  const ProductItemCard({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to Product Detail Screen
        final cartViewModel =
            Provider.of<CartViewModel>(context, listen: false);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChangeNotifierProvider.value(
              value: cartViewModel,
              child: ProductDetailScreen(product: product),
            ),
          ),
        );
      },
      child: Card(
        elevation: kCardElevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kBorderRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Product Image with Hero Animation
            Expanded(
              flex: 3,
              child: Hero(
                tag: 'product-${product.id}',
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(kBorderRadius),
                    topRight: Radius.circular(kBorderRadius),
                  ),
                  child: product.image != null
                      ? Image.network(
                          product.image!,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes !=
                                        null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[200],
                              child: const Icon(Icons.image_not_supported,
                                  size: 50),
                            );
                          },
                        )
                      : Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.image, size: 50),
                        ),
                ),
              ),
            ),

            // Product Details
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Product Title
                    Text(
                      product.title ?? 'No Title',
                      style: kNormalTextStyle(
                          14.0, kPrimaryTextColor, "Inter", true),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Rating Stars
                    if (product.rating != null)
                      Row(
                        children: [
                          ...List.generate(5, (index) {
                            double rate = product.rating!.rate ?? 0;
                            if (index < rate.floor()) {
                              return const Icon(Icons.star,
                                  size: 12, color: kAccentColor);
                            } else if (index < rate) {
                              return const Icon(Icons.star_half,
                                  size: 12, color: kAccentColor);
                            } else {
                              return Icon(Icons.star_border,
                                  size: 12, color: Colors.grey.shade400);
                            }
                          }),
                          const SizedBox(width: 4),
                          Text(
                            '(${product.rating!.count ?? 0})',
                            style: TextStyle(
                                fontSize: 10, color: Colors.grey.shade600),
                          ),
                        ],
                      ),

                    // Price and Add to Cart
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Price
                        Text(
                          '\$${product.price?.toStringAsFixed(2) ?? '0.00'}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: kNavyBlue, // Navy Blue price
                            fontFamily: 'Inter',
                          ),
                        ),

                        // Add to Cart Button
                        InkWell(
                          onTap: () async {
                            print(
                                "🛍️ ProductCard: Add to cart tapped for ${product.title}");
                            final cartViewModel = Provider.of<CartViewModel>(
                                context,
                                listen: false);
                            print(
                                "🛍️ ProductCard: CartViewModel instance - ${cartViewModel.hashCode}");

                            // Add to cart and wait for completion
                            try {
                              await cartViewModel.addToCart(
                                productId: product.id ?? 0,
                                title: product.title ?? '',
                                price: product.price ?? 0.0,
                                image: product.image,
                              );

                              print(
                                  "🛍️ ProductCard: Successfully added to cart");

                              // Show snackbar after successfully adding to cart
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text('${product.title} added to cart!'),
                                    duration: const Duration(seconds: 1),
                                    backgroundColor: kPrimaryColor,
                                  ),
                                );
                              }
                            } catch (e) {
                              print("❌ ProductCard: Error adding to cart - $e");
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        const Text('Error adding to cart!'),
                                    duration: const Duration(seconds: 2),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                          // Add to Cart Button - Small Navy Circle
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: kNavyBlue,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: kNavyBlue.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

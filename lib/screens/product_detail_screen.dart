import 'package:flutter/material.dart';
import 'package:flutter_mvvm_providers_sample/models/product_model.dart';
import 'package:flutter_mvvm_providers_sample/view_models/cart_view_model.dart';
import 'package:provider/provider.dart';
import '../utilities/constants.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({Key? key, required this.product})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Collapsible AppBar with Hero Image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            floating: false,
            backgroundColor: kNavyBlue,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                product.title ?? 'Product Details',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      offset: Offset(0, 1),
                      blurRadius: 3.0,
                      color: Color.fromARGB(128, 0, 0, 0),
                    ),
                  ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              background: Hero(
                tag: 'product-${product.id}',
                child: Container(
                  color: Colors.white,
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
                                  size: 100),
                            );
                          },
                        )
                      : Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.image, size: 100),
                        ),
                ),
              ),
            ),
          ),

          // Product Details Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Title
                  Text(
                    product.title ?? 'No Title',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: kNavyBlue,
                      fontFamily: 'Inter',
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Price - Large Gold/Amber
                  Text(
                    '\$${product.price?.toStringAsFixed(2) ?? '0.00'}',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: kGoldAccent,
                      fontFamily: 'Inter',
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Rating Section
                  if (product.rating != null)
                    Row(
                      children: [
                        ...List.generate(5, (index) {
                          double rate = product.rating!.rate ?? 0;
                          if (index < rate.floor()) {
                            return const Icon(Icons.star,
                                size: 24, color: kAccentColor);
                          } else if (index < rate) {
                            return const Icon(Icons.star_half,
                                size: 24, color: kAccentColor);
                          } else {
                            return Icon(Icons.star_border,
                                size: 24, color: Colors.grey.shade400);
                          }
                        }),
                        const SizedBox(width: 8),
                        Text(
                          '${product.rating!.rate?.toStringAsFixed(1) ?? '0.0'} (${product.rating!.count ?? 0} reviews)',
                          style: kNormalTextStyle(
                              16.0, Colors.grey.shade700, "Inter", false),
                        ),
                      ],
                    ),

                  const SizedBox(height: 24),

                  // Category
                  if (product.category != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: kNavyBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: kNavyBlue, width: 1),
                      ),
                      child: Text(
                        product.category!.toUpperCase(),
                        style: kNormalTextStyle(12.0, kNavyBlue, "Inter", true),
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Description Section
                  Text(
                    'Description',
                    style: kNormalTextStyle(
                        20.0, kPrimaryTextColor, "Inter", true),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    product.description ?? 'No description available.',
                    style: kNormalTextStyle(
                        16.0, Colors.grey.shade700, "Inter", false),
                    textAlign: TextAlign.justify,
                  ),

                  const SizedBox(height: 100), // Space for bottom button
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom Add to Cart Button
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Consumer<CartViewModel>(
            builder: (context, cartViewModel, child) {
              return ElevatedButton(
                onPressed: () async {
                  print(
                      "🛍️ DetailScreen: Add to cart tapped for ${product.title}");
                  try {
                    await cartViewModel.addToCart(
                      productId: product.id ?? 0,
                      title: product.title ?? '',
                      price: product.price ?? 0.0,
                      image: product.image,
                    );

                    print("🛍️ DetailScreen: Successfully added to cart");

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${product.title} added to cart!'),
                          duration: const Duration(seconds: 1),
                          backgroundColor: kSuccessColor,
                        ),
                      );
                    }
                  } catch (e) {
                    print("❌ DetailScreen: Error adding to cart - $e");
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Error adding to cart!'),
                          duration: Duration(seconds: 2),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kNavyBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add_shopping_cart, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Add to Cart',
                      style:
                          kNormalTextStyle(18.0, Colors.white, "Inter", true),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

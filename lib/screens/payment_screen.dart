import 'package:flutter/material.dart';
import 'package:flutter_mvvm_providers_sample/screens/home_screen.dart';
import 'package:flutter_mvvm_providers_sample/view_models/cart_view_model.dart';
import 'package:provider/provider.dart';
import '../utilities/constants.dart';

enum PaymentMethod { cashOnDelivery, card }

class PaymentScreen extends StatefulWidget {
  final Map<String, String> shippingData;

  const PaymentScreen({Key? key, required this.shippingData}) : super(key: key);

  @override
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethod _selectedPaymentMethod = PaymentMethod.cashOnDelivery;
  final _cardFormKey = GlobalKey<FormState>();

  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();

  bool _isProcessing = false;

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder(CartViewModel cartViewModel) async {
    setState(() {
      _isProcessing = true;
    });

    // Validate card form if card payment is selected
    if (_selectedPaymentMethod == PaymentMethod.card) {
      if (!_cardFormKey.currentState!.validate()) {
        setState(() {
          _isProcessing = false;
        });
        return;
      }
    }

    // Show loading dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Processing your order...'),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Simulate API delay (2 seconds)
    await Future.delayed(const Duration(seconds: 2));

    // Clear the cart
    await cartViewModel.clearCart();

    // Close loading dialog
    if (mounted) {
      Navigator.pop(context);
    }

    // Show success dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kLargeBorderRadius),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: kSuccessColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: kSuccessColor,
                  size: 50,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Order Placed!',
                style: kNormalTextStyle(24.0, kPrimaryTextColor, "Inter", true),
              ),
              const SizedBox(height: 8),
              Text(
                'Your order has been successfully placed.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Delivery to: ${widget.shippingData['city']}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                // Close dialog and navigate to Home
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kSuccessColor,
                minimumSize: const Size(double.infinity, 45),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(kBorderRadius),
                ),
              ),
              child: Text(
                'Continue Shopping',
                style: kNormalTextStyle(16.0, Colors.white, "Inter", true),
              ),
            ),
          ],
        ),
      );
    }

    setState(() {
      _isProcessing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Payment',
          style: kNormalTextStyle(20.0, Colors.white, "Inter", true),
        ),
        backgroundColor: kPrimaryColor,
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress Indicator
            Row(
              children: [
                _buildProgressStep(1, 'Cart', true),
                Expanded(child: _buildProgressLine(true)),
                _buildProgressStep(2, 'Shipping', true),
                Expanded(child: _buildProgressLine(true)),
                _buildProgressStep(3, 'Payment', true),
              ],
            ),
            const SizedBox(height: 32),

            // Section Title
            Text(
              'Payment Method',
              style: kNormalTextStyle(24.0, kPrimaryTextColor, "Inter", true),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose how you want to pay',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 24),

            // Payment Method Selection
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(kLargeBorderRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Cash on Delivery Option
                  RadioListTile<PaymentMethod>(
                    value: PaymentMethod.cashOnDelivery,
                    groupValue: _selectedPaymentMethod,
                    onChanged: (value) {
                      setState(() {
                        _selectedPaymentMethod = value!;
                      });
                    },
                    title: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kSuccessColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.home, color: kSuccessColor),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Cash on Delivery',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                    subtitle: const Padding(
                      padding: EdgeInsets.only(left: 52, top: 4),
                      child: Text(
                        'Pay when you receive',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                    activeColor: kPrimaryColor,
                  ),
                  const Divider(height: 1),

                  // Pay with Card Option
                  RadioListTile<PaymentMethod>(
                    value: PaymentMethod.card,
                    groupValue: _selectedPaymentMethod,
                    onChanged: (value) {
                      setState(() {
                        _selectedPaymentMethod = value!;
                      });
                    },
                    title: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kPrimaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.credit_card,
                              color: kPrimaryColor),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Pay with Card',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                    subtitle: const Padding(
                      padding: EdgeInsets.only(left: 52, top: 4),
                      child: Text(
                        'Credit or Debit Card',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                    activeColor: kPrimaryColor,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Card Form (Conditional)
            if (_selectedPaymentMethod == PaymentMethod.card) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(kLargeBorderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Form(
                  key: _cardFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Card Details',
                        style: kNormalTextStyle(
                            18.0, kPrimaryTextColor, "Inter", true),
                      ),
                      const SizedBox(height: 16),

                      // Card Number
                      TextFormField(
                        controller: _cardNumberController,
                        keyboardType: TextInputType.number,
                        maxLength: 16,
                        decoration: InputDecoration(
                          labelText: 'Card Number',
                          hintText: '1234 5678 9012 3456',
                          prefixIcon: const Icon(Icons.credit_card),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(kBorderRadius),
                          ),
                          filled: true,
                          fillColor: kBackgroundColor,
                          counterText: '',
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter card number';
                          }
                          if (value.length != 16) {
                            return 'Card number must be 16 digits';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          // Expiry Date
                          Expanded(
                            child: TextFormField(
                              controller: _expiryController,
                              keyboardType: TextInputType.datetime,
                              maxLength: 5,
                              decoration: InputDecoration(
                                labelText: 'Expiry',
                                hintText: 'MM/YY',
                                prefixIcon: const Icon(Icons.calendar_today),
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(kBorderRadius),
                                ),
                                filled: true,
                                fillColor: kBackgroundColor,
                                counterText: '',
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required';
                                }
                                if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(value)) {
                                  return 'Format: MM/YY';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),

                          // CVV
                          Expanded(
                            child: TextFormField(
                              controller: _cvvController,
                              keyboardType: TextInputType.number,
                              maxLength: 3,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: 'CVV',
                                hintText: '123',
                                prefixIcon: const Icon(Icons.lock_outline),
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(kBorderRadius),
                                ),
                                filled: true,
                                fillColor: kBackgroundColor,
                                counterText: '',
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Required';
                                }
                                if (value.length != 3) {
                                  return '3 digits';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Order Summary
            Consumer<CartViewModel>(
              builder: (context, cartViewModel, child) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(kBorderRadius),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Items (${cartViewModel.cartItemCount})',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontFamily: 'Inter',
                            ),
                          ),
                          Text(
                            '\$${cartViewModel.totalPrice.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Shipping',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontFamily: 'Inter',
                            ),
                          ),
                          const Text(
                            'FREE',
                            style: TextStyle(
                              fontSize: 14,
                              color: kSuccessColor,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: kNormalTextStyle(
                                18.0, kPrimaryTextColor, "Inter", true),
                          ),
                          Text(
                            '\$${cartViewModel.totalPrice.toStringAsFixed(2)}',
                            style: kNormalTextStyle(
                                24.0, kPrimaryColor, "Inter", true),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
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
                onPressed:
                    _isProcessing ? null : () => _placeOrder(cartViewModel),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedPaymentMethod == PaymentMethod.card
                      ? kPrimaryColor
                      : kSuccessColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(kBorderRadius),
                  ),
                  elevation: 0,
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _selectedPaymentMethod == PaymentMethod.card
                                ? Icons.payment
                                : Icons.check_circle,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _selectedPaymentMethod == PaymentMethod.card
                                ? 'Pay Now'
                                : 'Place Order',
                            style: kNormalTextStyle(
                                18.0, Colors.white, "Inter", true),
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

  Widget _buildProgressStep(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isActive ? kPrimaryColor : Colors.grey.shade300,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$step',
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey.shade600,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isActive ? kPrimaryColor : Colors.grey.shade600,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressLine(bool isActive) {
    return Container(
      height: 2,
      margin: const EdgeInsets.only(bottom: 20),
      color: isActive ? kPrimaryColor : Colors.grey.shade300,
    );
  }
}

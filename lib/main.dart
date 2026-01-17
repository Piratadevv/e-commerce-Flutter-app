import 'package:flutter/material.dart';
import 'package:flutter_mvvm_providers_sample/screens/home_screen.dart';
import 'package:flutter_mvvm_providers_sample/screens/login_screen.dart';
import 'package:flutter_mvvm_providers_sample/utilities/preference_utils.dart';
import 'package:flutter_mvvm_providers_sample/view_models/auth_view_model.dart';
import 'package:flutter_mvvm_providers_sample/view_models/product_view_model.dart';
import 'package:flutter_mvvm_providers_sample/view_models/admin_view_model.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize PreferenceUtils
  await PreferenceUtils.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => ProductViewModel()),
        ChangeNotifierProxyProvider<ProductViewModel, AdminViewModel>(
          create: (context) => AdminViewModel(
            productViewModel:
                Provider.of<ProductViewModel>(context, listen: false),
          ),
          update: (context, productViewModel, adminViewModel) =>
              adminViewModel ??
              AdminViewModel(productViewModel: productViewModel),
        ),
      ],
      child: MaterialApp(
        title: 'Mercato',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          // Mercato Color Scheme
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0A192F), // Navy Blue
            primary: const Color(0xFF0A192F), // Navy Blue
            secondary: const Color(0xFFFFC107), // Gold/Amber
            background: const Color(0xFFF5F6F8), // Light Grey
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: const Color(0xFFF5F6F8), // Light Grey

          // AppBar Theme - Flat Navy Blue
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF0A192F), // Navy Blue
            foregroundColor: Colors.white,
            elevation: 0, // Flat design
            centerTitle: false,
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: 'Inter',
            ),
            iconTheme: IconThemeData(color: Colors.white),
          ),

          // TextField/InputDecoration Theme - Rounded with Navy focus
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF0A192F), width: 2),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),

          // ElevatedButton Theme - Navy Blue, Rounded
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A192F), // Navy Blue
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Card Theme - White with elevation
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),

          // Text Theme
          textTheme: const TextTheme(
            headlineLarge: TextStyle(
              color: Color(0xFF0A192F),
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
            headlineMedium: TextStyle(
              color: Color(0xFF0A192F),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            bodyLarge: TextStyle(
              color: Color(0xff222222),
              fontSize: 16,
            ),
            bodyMedium: TextStyle(
              color: Color(0xff666666),
              fontSize: 14,
            ),
          ),

          useMaterial3: true,
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

// Wrapper widget to check authentication status
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Check if user is logged in
    final isLoggedIn = AuthViewModel.isLoggedIn();

    // Route to appropriate screen
    if (isLoggedIn) {
      return const HomeScreen();
    } else {
      return const LoginScreen();
    }
  }
}

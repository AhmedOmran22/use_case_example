// lib/app.dart
import 'package:flutter/material.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/cart/presentation/pages/cart_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShopApp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const LoginPage(),
      routes: {'/login': (_) => const LoginPage(), '/cart': (_) => const CartPage()},
    );
  }
}

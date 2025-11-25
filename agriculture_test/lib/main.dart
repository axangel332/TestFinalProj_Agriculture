import 'package:agriculture_test/providers/buyer_dashboard.dart';
import 'package:agriculture_test/providers/supplier_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Screens
import 'services/auth/login_screen.dart';
import 'services/auth/register_screen.dart';
import 'providers/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AgricultureApp());
}

class AgricultureApp extends StatelessWidget {
  const AgricultureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriConnect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),

      // 👇 Start app with HomeScreen instead of LoginScreen
      home: const HomeScreen(),

      routes: {
        '/home': (context) => const HomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/buyerHome': (context) => const BuyerDashboard(),
        '/supplierHome': (context) {
          final supplierId =
              ModalRoute.of(context)!.settings.arguments as String;
          return SupplierDashboard(supplierId: supplierId);
        },
      },
    );
  }
}

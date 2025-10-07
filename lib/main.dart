import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/product_service.dart';
import 'screens/product_form.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_tabs.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => ProductService()),
      ],
      child: MaterialApp(
        title: 'App con Login',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        initialRoute: '/login',
        routes: {
          '/login': (c) => const LoginScreen(),
          '/register': (c) => const RegisterScreen(),
          '/tabs': (c) => const AuthGuard(child: HomeTabs()),
          '/product/new': (c) => const AuthGuard(child: ProductFormScreen()),
        },
      ),
    );
  }
}

/// Widget que protege rutas que requieren autenticación.
class AuthGuard extends StatelessWidget {
  final Widget child;
  const AuthGuard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    if (!auth.isLoggedIn) {
      // Si no está logueado redirige a login
      // Usamos addPostFrameCallback para navegar después del build sin usar context de forma insegura
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/login');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return child;
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';
import '../widgets/responsive_scaffold.dart';
import 'product_form.dart';

class HomeTabs extends StatefulWidget {
  const HomeTabs({super.key});

  @override
  State<HomeTabs> createState() => _HomeTabsState();
}

class _HomeTabsState extends State<HomeTabs> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  Widget _buildHome(BuildContext context) {
    final products = context.watch<ProductService>().items;

    if (products.isEmpty) {
      return Center(
        child: Text('No hay productos. Usa el botón + para agregar.', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: products.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, idx) {
        final p = products[idx];
        return ListTile(
          title: Text(p.name),
          subtitle: Text('${p.quantity} uds • \$${p.price.toStringAsFixed(2)}'),
          trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => context.read<ProductService>().removeProduct(p.id)),
        );
      },
    );
  }

  static const List<Widget> _pages = <Widget>[
    // Placeholder entries for tabs index mapping; Home será construido dinámicamente
    SizedBox.shrink(),
    Center(child: Text('Profile', style: TextStyle(fontSize: 22))),
    Center(child: Text('Settings', style: TextStyle(fontSize: 22))),
    Center(child: Text('Logout', style: TextStyle(fontSize: 22))),
  ];

  void _onTap(int idx) async {
    if (idx == 3) {
      // Logout
      final auth = context.read<AuthService>();
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Cerrar sesión'),
          content: const Text('¿Desea cerrar sesión?'),
          actions: [
            TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('Cancelar')),
            TextButton(onPressed: () => Navigator.of(c).pop(true), child: const Text('Salir')),
          ],
        ),
      );

      if (confirmed == true) {
        await auth.logout();
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.of(context).pushReplacementNamed('/login');
        });
      }
      return;
    }

    setState(() => _currentIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthService>().userEmail;

    return ResponsiveScaffold(
      appBar: AppBar(
        title: Text('Bienvenido ${user ?? ''}'),
      ),
      body: _currentIndex == 0 ? _buildHome(context) : _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTap,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
          BottomNavigationBarItem(icon: Icon(Icons.logout), label: 'Logout'),
        ],
      ),
      // FloatingActionButton para crear nuevo producto cuando estamos en Home
      // lo colocamos a nivel de Scaffold usando el mismo widget ResponsiveScaffold
      // por simplicidad, envolver el Scaffold no fue necesario; aquí añadimos
      // un FAB condicional devolviendo un Scaffold con floatingActionButton.
      floatingActionButton: _currentIndex == 0 ? FloatingActionButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProductFormScreen())),
        child: const Icon(Icons.add),
      ) : null,
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/product.dart';

class ProductService extends ChangeNotifier {
  final List<Product> _items = [];
  final _uuid = const Uuid();

  List<Product> get items => List.unmodifiable(_items);

  void addProduct({required String name, required double price, required int quantity, String? description}) {
    final product = Product(
      id: _uuid.v4(),
      name: name,
      price: price,
      quantity: quantity,
      description: description,
    );
    _items.insert(0, product);
    notifyListeners();
  }

  void removeProduct(String id) {
    _items.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

import 'package:flutter/material.dart';

class CartProvider with ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];

  List<Map<String, dynamic>> get items => _items;

  void addToCart(Map<String, dynamic> product) {
    final index =
    _items.indexWhere((item) => item['name'] == product['name']);
    if (index != -1) {
      _items[index]['quantity'] += 1;
    } else {
      _items.add({
        'name': product['name'],
        'price': product['price'],
        'quantity': 1,
      });
    }
    notifyListeners();
  }

  void removeFromCart(String name) {
    _items.removeWhere((item) => item['name'] == name);
    notifyListeners();
  }

  double get total {
    double sum = 0;
    for (var item in _items) {
      sum += (item['price'] * item['quantity']);
    }
    return sum;
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}

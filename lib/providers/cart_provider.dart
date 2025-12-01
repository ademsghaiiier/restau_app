import 'package:flutter/material.dart';

class CartProvider with ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];

  List<Map<String, dynamic>> get items => _items;

  // ✔ Ajouter au panier
  void addToCart(Map<String, dynamic> product) {
    final index = _items.indexWhere((item) => item['name'] == product['name']);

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

  // ✔ Supprimer totalement un produit
  void removeFromCart(String name) {
    _items.removeWhere((item) => item['name'] == name);
    notifyListeners();
  }

  // ➕ Augmenter quantité
  void increaseQuantity(String name) {
    final index = _items.indexWhere((item) => item['name'] == name);
    if (index != -1) {
      _items[index]['quantity'] += 1;
      notifyListeners();
    }
  }

  // ➖ Diminuer quantité
  void decreaseQuantity(String name) {
    final index = _items.indexWhere((item) => item['name'] == name);
    if (index != -1) {
      if (_items[index]['quantity'] > 1) {
        _items[index]['quantity'] -= 1;
      } else {
        _items.removeAt(index); // si quantité = 0 → supprimer
      }
      notifyListeners();
    }
  }

  // ✔ Total du panier
  double get total {
    double sum = 0;
    for (var item in _items) {
      sum += item['price'] * item['quantity'];
    }
    return sum;
  }

  // ✔ Vider panier
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}

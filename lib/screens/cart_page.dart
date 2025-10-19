import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../providers/cart_provider.dart';
import '../services/pdf_service.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<void> _validerCommande(BuildContext context, CartProvider cart) async {
    final pdfService = PdfService();
    final pdfData = await pdfService.generateOrderPdf(cart.items, cart.total);

    final db = FirebaseFirestore.instance;

    // 🧾 Enregistrement de la commande dans Firestore
    await db.collection('orders').add({
      'date': DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
      'items': cart.items, // ✅ Liste de maps
      'total': cart.total,
      'status': 'en attente',
      'table': currentTable ?? 'inconnue',
    });

    // 🖨️ Génération du PDF local
    await Printing.layoutPdf(onLayout: (format) async => pdfData);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Commande validée et PDF généré ✅'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    cart.clearCart();
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 2,
        backgroundColor: const Color(0xFF2E7D32),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.network(
              'https://static.vecteezy.com/system/resources/previews/052/792/818/non_2x/restaurant-logo-design-vector.jpg',
              height: 30,
            ),
            const SizedBox(width: 10),
            const Text('Mon Panier'),
          ],
        ),
      ),
      body: cart.items.isEmpty
          ? const Center(
        child: Text(
          'Votre panier est vide 🛒',
          style: TextStyle(
            fontSize: 18,
            color: Colors.black54,
          ),
        ),
      )
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              itemCount: cart.items.length,
              itemBuilder: (context, index) {
                final item = cart.items[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 3,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.shade100,
                      child: const Icon(Icons.fastfood, color: Colors.green),
                    ),
                    title: Text(
                      item['name'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${item['price']} DT × ${item['quantity']}',
                      style: const TextStyle(color: Colors.black54),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => cart.removeFromCart(item['name']),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total :',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${cart.total.toStringAsFixed(2)} DT',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async => await _validerCommande(context, cart),
                    icon: const Icon(Icons.check_circle_outline, size: 22),
                    label: const Text(
                      'Valider la commande',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

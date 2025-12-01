import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../providers/cart_provider.dart';
import '../services/pdf_service.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<void> _validerCommande(BuildContext context, CartProvider cart) async {
    final pdfService = PdfService();
    await pdfService.generateOrderPdf(cart.items, cart.total);

    final db = FirebaseFirestore.instance;

    await db.collection('orders').add({
      'date': DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
      'items': cart.items,
      'total': cart.total,
      'status': 'en attente',
      'table': currentTable ?? 'inconnue',
    });

    cart.clearCart();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Commande validée ✔️'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final items = cart.items;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green.shade700,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shopping_cart, color: Colors.white),
            const SizedBox(width: 10),
            const Text(
              "Mon Panier",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),

      // 🌈 Background premium
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade800, Colors.green.shade400, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: items.isEmpty
            ? const Center(
          child: Text(
            'Votre panier est vide 🛒',
            style: TextStyle(fontSize: 20, color: Colors.white),
          ),
        )
            : Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.green.shade100,
                        child: const Icon(Icons.fastfood_rounded,
                            color: Colors.green, size: 28),
                      ),

                      title: Text(
                        item['name'],
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),

                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 6),

                          // 🔥 Row quantité
                          Row(
                            children: [
                              // ➖
                              InkWell(
                                onTap: () =>
                                    cart.decreaseQuantity(item['name']),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(6),
                                  child: const Icon(Icons.remove,
                                      color: Colors.red, size: 20),
                                ),
                              ),

                              const SizedBox(width: 12),

                              Text(
                                "${item['quantity']}",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(width: 12),

                              // ➕
                              InkWell(
                                onTap: () =>
                                    cart.increaseQuantity(item['name']),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(6),
                                  child: const Icon(Icons.add,
                                      color: Colors.green, size: 20),
                                ),
                              ),

                              const Spacer(),

                              // 💵 Prix
                              Text(
                                "${item['price']} DT",
                                style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.black54,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ],
                      ),

                      // ❌ icône supprimer
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_forever,
                            color: Colors.red, size: 30),
                        onPressed: () =>
                            cart.removeFromCart(item['name']),
                      ),
                    ),
                  );
                },
              ),
            ),

            // 🔥 TOTAL + bouton valider
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(30)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, -2),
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
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${cart.total.toStringAsFixed(2)} DT',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async =>
                      await _validerCommande(context, cart),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        padding:
                        const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),
                      child: const Text(
                        "VALIDER LA COMMANDE",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

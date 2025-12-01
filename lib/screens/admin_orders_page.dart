import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  final db = FirebaseFirestore.instance;

  String selectedFilter = 'Toutes';
  bool sortDescending = true;

  Color _statusColor(String status) {
    switch (status) {
      case 'validée':
        return const Color(0xFF2196F3);
      case 'livrée':
        return const Color(0xFF4CAF50);
      default:
        return const Color(0xFFFF9800);
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'validée':
        return Icons.check_circle_outline;
      case 'livrée':
        return Icons.local_shipping_rounded;
      default:
        return Icons.timelapse;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.green.shade100,
              Colors.green.shade50,
              Colors.white,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Column(
          children: [
            // 🌟 APPBAR CUSTOM AVEC RETOUR
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade800, Colors.green.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              child: Row(
                children: [
                  // 🔙 Retour
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),

                  const SizedBox(width: 5),

                  // 🌟 titre centré + logo
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.network(
                          'https://static.vecteezy.com/system/resources/previews/052/792/818/non_2x/restaurant-logo-design-vector.jpg',
                          height: 35,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          "Liste des Commandes",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 🔽 Tri
                  IconButton(
                    tooltip: sortDescending
                        ? "Trier par plus récentes"
                        : "Trier par plus anciennes",
                    icon: Icon(
                      sortDescending ? Icons.arrow_downward : Icons.arrow_upward,
                      color: Colors.white,
                      size: 28,
                    ),
                    onPressed: () {
                      setState(() {
                        sortDescending = !sortDescending;
                      });
                    },
                  ),
                ],
              ),
            ),

            // 🌟 BARRE DE FILTRE
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('Toutes', Colors.grey),
                    _buildFilterChip('en attente', Colors.orange),
                    _buildFilterChip('validée', Colors.blue),
                    _buildFilterChip('livrée', Colors.green),
                  ],
                ),
              ),
            ),

            // 🎯 LISTE DES COMMANDES
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: db
                    .collection('orders')
                    .orderBy('date', descending: sortDescending)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final allOrders = snapshot.data!.docs;
                  final filteredOrders = selectedFilter == 'Toutes'
                      ? allOrders
                      : allOrders.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return data['status'] == selectedFilter;
                  }).toList();

                  if (filteredOrders.isEmpty) {
                    return const Center(
                      child: Text(
                        "Aucune commande disponible",
                        style: TextStyle(fontSize: 16, color: Colors.black54),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: filteredOrders.length,
                    itemBuilder: (context, index) {
                      final doc = filteredOrders[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final orderId = doc.id;

                      final status = data['status'];
                      final date = data['date'];
                      final table = data['table'];
                      final total = data['total'];
                      final items =
                      List<Map<String, dynamic>>.from(data['items'] ?? []);

                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOut,
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),

                        child: Padding(
                          padding: const EdgeInsets.all(16.0),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 🧾 HEADER + BADGES
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    "Commande",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  Row(
                                    children: [
                                      Chip(
                                        backgroundColor: Colors.teal.shade50,
                                        label: Text(
                                          "🪑 Table $table",
                                          style: const TextStyle(
                                            color: Colors.teal,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Chip(
                                        avatar: Icon(
                                          _statusIcon(status),
                                          color: _statusColor(status),
                                          size: 20,
                                        ),
                                        backgroundColor:
                                        _statusColor(status).withOpacity(0.15),
                                        label: Text(
                                          status.toUpperCase(),
                                          style: TextStyle(
                                            color: _statusColor(status),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),
                              Text("📅 Date : $date",
                                  style: const TextStyle(color: Colors.black54)),
                              Text("💵 Total : ${total.toStringAsFixed(2)} DT",
                                  style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.w700)),
                              const Divider(height: 20),

                              // 🍽️ DETAILS PRODUITS
                              ...items.map((item) {
                                return Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item['name'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      "${item['quantity']}x",
                                      style:
                                      const TextStyle(color: Colors.black54),
                                    ),
                                    Text("${item['price']} DT"),
                                  ],
                                );
                              }),

                              const SizedBox(height: 12),

                              // 🔧 ACTIONS
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      String newStatus;

                                      if (status == 'en attente') {
                                        newStatus = 'validée';
                                      } else if (status == 'validée') {
                                        newStatus = 'livrée';
                                      } else {
                                        newStatus = 'en attente';
                                      }

                                      await db
                                          .collection('orders')
                                          .doc(orderId)
                                          .update({'status': newStatus});
                                    },
                                    icon: const Icon(Icons.sync),
                                    label: const Text("Statut"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _statusColor(status),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  ElevatedButton.icon(
                                    onPressed: () async {
                                      final confirm = await _confirmDelete(context);

                                      if (confirm == true) {
                                        await db.collection('orders').doc(orderId).delete();

                                        if (!mounted) return;

                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(const SnackBar(
                                          content: Text("Commande supprimée ✔️"),
                                          backgroundColor: Colors.red,
                                        ));
                                      }
                                    },
                                    icon: const Icon(Icons.delete_forever),
                                    label: const Text("Supprimer"),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.redAccent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🌟 Dialogue suppression
  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 60, color: Colors.redAccent),
              const SizedBox(height: 10),
              const Text(
                "Supprimer la commande ?",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Cette action est irréversible.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.black54),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    child: const Text("Annuler"),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style:
                    ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    child: const Text("Supprimer"),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  // 🌟 Filter chips (MODIFIÉ ICI)
  Widget _buildFilterChip(String label, Color color) {
    final isActive = selectedFilter == label;

    // 🔽 Taille réduite pour le chip "en attente"
    final double fontSize = label == 'en attente' ? 12 : 14;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: ChoiceChip(
        label: Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: fontSize,
            color: isActive ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        selected: isActive,
        selectedColor: color,
        backgroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        onSelected: (_) => setState(() => selectedFilter = label),
      ),
    );
  }
}

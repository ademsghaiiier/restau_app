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
        return Colors.blueAccent;
      case 'livrée':
        return Colors.green;
      default:
        return Colors.orangeAccent;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'validée':
        return Icons.check_circle_outline;
      case 'livrée':
        return Icons.local_shipping_outlined;
      default:
        return Icons.access_time;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.network(
              'https://static.vecteezy.com/system/resources/previews/052/792/818/non_2x/restaurant-logo-design-vector.jpg',
              height: 28,
            ),
            const SizedBox(width: 10),
            const Text(
              'Liste des commandes',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: sortDescending
                ? "Trier par plus récentes"
                : "Trier par plus anciennes",
            icon: Icon(
              sortDescending ? Icons.arrow_downward : Icons.arrow_upward,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                sortDescending = !sortDescending;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔍 Barre de filtre
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.white,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterButton('Toutes', Colors.grey),
                  _buildFilterButton('en attente', Colors.orangeAccent),
                  _buildFilterButton('validée', Colors.blueAccent),
                  _buildFilterButton('livrée', Colors.green),
                ],
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: db
                  .collection('orders')
                  .orderBy('date', descending: sortDescending)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Aucune commande trouvée'));
                }

                // 🔎 Filtrage local
                final allOrders = snapshot.data!.docs;
                final filteredOrders = selectedFilter == 'Toutes'
                    ? allOrders
                    : allOrders.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return data['status'] == selectedFilter;
                }).toList();

                if (filteredOrders.isEmpty) {
                  return Center(
                    child: Text(
                      'Aucune commande "$selectedFilter"',
                      style: const TextStyle(color: Colors.black54),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    final data =
                    filteredOrders[index].data() as Map<String, dynamic>;
                    final orderId = filteredOrders[index].id;
                    final status = data['status'] ?? 'en attente';
                    final total = data['total'] ?? 0.0;
                    final date = data['date'] ?? '';
                    final table = data['table'] ?? 'inconnue';
                    final items =
                    List<Map<String, dynamic>>.from(data['items'] ?? []);

                    return Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 🧾 En-tête commande
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Commande ",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Row(
                                  children: [
                                    // 🪑 Badge Table
                                    Chip(
                                      backgroundColor:
                                      Colors.teal.shade50,
                                      label: Text(
                                        '🪑 Table $table',
                                        style: const TextStyle(
                                            color: Colors.teal,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    // 🎨 Badge Statut
                                    Chip(
                                      backgroundColor:
                                      _statusColor(status).withOpacity(0.2),
                                      avatar: Icon(_statusIcon(status),
                                          color: _statusColor(status),
                                          size: 18),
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
                            Text("Date : $date",
                                style:
                                const TextStyle(color: Colors.black54)),
                            Text("Total : ${total.toStringAsFixed(2)} DT",
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green)),
                            const Divider(height: 20),

                            // 🍕 Liste des produits
                            ...items.map((item) {
                              return Padding(
                                padding:
                                const EdgeInsets.symmetric(vertical: 4.0),
                                child: Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(item['name'],
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w500)),
                                    ),
                                    Text(
                                      "${item['quantity']}x",
                                      style: const TextStyle(
                                          color: Colors.black54),
                                    ),
                                    Text(
                                      "${item['price']} DT",
                                      style: const TextStyle(
                                          color: Colors.black87),
                                    ),
                                  ],
                                ),
                              );
                            }),

                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton.icon(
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
                                icon: const Icon(Icons.update),
                                label: const Text('Changer statut'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _statusColor(status),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(30)),
                                ),
                              ),
                            )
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
    );
  }

  // 🔘 Bouton de filtre réutilisable
  Widget _buildFilterButton(String label, Color color) {
    final bool isActive = selectedFilter == label;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: ChoiceChip(
        label: Text(
          label.toUpperCase(),
          style: TextStyle(
            color: isActive ? Colors.white : color,
            fontWeight: FontWeight.bold,
          ),
        ),
        selected: isActive,
        selectedColor: color,
        backgroundColor: Colors.grey.shade200,
        onSelected: (_) {
          setState(() {
            selectedFilter = label;
          });
        },
      ),
    );
  }
}

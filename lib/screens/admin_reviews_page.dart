import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminReviewsPage extends StatelessWidget {
  const AdminReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      // 🌟 APPBAR PREMIUM
      appBar: AppBar(
        elevation: 6,
        backgroundColor: Colors.blueGrey.shade700,
        centerTitle: true,
        title: Row(
          children: const [
            Icon(Icons.rate_review_rounded, color: Colors.white),
            SizedBox(width: 10),
            Text(
              "Avis des Clients",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),

      // 🌈 BACKGROUND GRADIENT PREMIUM
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.blueGrey.shade50,
              Colors.blueGrey.shade100,
              Colors.white,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: StreamBuilder<QuerySnapshot>(
          stream: db
              .collection('reviews')
              .orderBy('date', descending: true)
              .snapshots(),

          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final reviews = snap.data!.docs;

            if (reviews.isEmpty) {
              return const Center(
                child: Text(
                  "Aucun avis pour le moment 😕",
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reviews.length,
              itemBuilder: (context, i) {
                final doc = reviews[i];
                final data = doc.data() as Map<String, dynamic>;

                final rating = data['rating'] ?? 0;
                final comment = data['comment'] ?? "";
                final dateStr = data['date'] ?? "";
                final date = dateStr.isNotEmpty
                    ? DateFormat('yyyy-MM-dd HH:mm').parse(dateStr)
                    : null;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOut,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: Colors.white.withOpacity(0.95),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ⭐ ÉTOILES
                      Row(
                        children: List.generate(
                          rating,
                              (_) => const Icon(Icons.star_rounded,
                              color: Colors.amber, size: 26),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // 💬 COMMENTAIRE
                      Text(
                        comment,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 🕒 DATE
                      if (date != null)
                        Text(
                          "📅 ${DateFormat('dd MMM yyyy - HH:mm').format(date)}",
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),

                      const SizedBox(height: 10),

                      // 🗑 BOUTON SUPPRIMER
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => Dialog(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                child: Padding(
                                  padding: const EdgeInsets.all(22),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.warning_amber_rounded,
                                          size: 60, color: Colors.redAccent),
                                      const SizedBox(height: 10),
                                      const Text(
                                        "Supprimer cet avis ?",
                                        style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 10),
                                      const Text(
                                        "Cette action est irréversible.",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.black54),
                                      ),
                                      const SizedBox(height: 20),
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.end,
                                        children: [
                                          TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, false),
                                              child: const Text("Annuler")),
                                          ElevatedButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                              Colors.redAccent,
                                            ),
                                            child: const Text("Supprimer"),
                                          ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            );

                            if (confirm == true) {
                              await db.collection('reviews').doc(doc.id).delete();
                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Avis supprimé ✔️"),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.delete_outline, size: 20),
                          label: const Text("Supprimer"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 10),
                          ),
                        ),
                      )
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

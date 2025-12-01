import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key});

  @override
  State<AdminProductsPage> createState() => _AdminProductsPageState();
}

class _AdminProductsPageState extends State<AdminProductsPage> {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController descCtrl = TextEditingController();
  final TextEditingController priceCtrl = TextEditingController();
  final TextEditingController imageCtrl = TextEditingController();

  String? selectedCategory;

  // 🔥 CHARGER LES CATEGORIES
  Future<List<String>> _getCategories() async {
    final snapshot = await db.collection('categories').get();
    return snapshot.docs.map((e) => e['name'].toString()).toList();
  }

  // 🧊 TEXTFIELDS PREMIUM
  Widget _customField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    bool number = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.green.shade700),
        labelText: label,
        filled: true,
        fillColor: Colors.white.withOpacity(0.9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  // 🧊 DIALOG PREMIUM
  void _showProductDialog({
    required String title,
    required VoidCallback onConfirm,
  }) async {
    final categories = await _getCategories();
    if (categories.isEmpty) {
      selectedCategory = null;
    } else if (!categories.contains(selectedCategory)) {
      selectedCategory = categories.first;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),

                      _customField(
                          controller: nameCtrl,
                          icon: Icons.fastfood_rounded,
                          label: "Nom du produit"),
                      const SizedBox(height: 12),

                      _customField(
                          controller: descCtrl,
                          icon: Icons.description_outlined,
                          label: "Description"),
                      const SizedBox(height: 12),

                      _customField(
                          controller: priceCtrl,
                          icon: Icons.attach_money,
                          label: "Prix",
                          number: true),
                      const SizedBox(height: 12),

                      _customField(
                          controller: imageCtrl,
                          icon: Icons.image_outlined,
                          label: "Image URL"),
                      const SizedBox(height: 12),

                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: "Catégorie",
                          prefixIcon: const Icon(Icons.category_outlined, color: Colors.green),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        value: selectedCategory,
                        items: categories
                            .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                            .toList(),
                        onChanged: (value) =>
                            setStateDialog(() => selectedCategory = value),
                      ),

                      const SizedBox(height: 22),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            child: const Text("Annuler"),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 20),
                            ),
                            onPressed: onConfirm,
                            child: const Text(
                              "Confirmer",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ➕ AJOUTER PRODUIT
  void _addProduct() {
    _showProductDialog(
      title: "Ajouter un produit",
      onConfirm: () async {
        await db.collection('products').add({
          'name': nameCtrl.text.trim(),
          'description': descCtrl.text.trim(),
          'price': double.tryParse(priceCtrl.text) ?? 0.0,
          'imageUrl': imageCtrl.text.trim(),
          'categoryId': selectedCategory,
        });

        nameCtrl.clear();
        descCtrl.clear();
        priceCtrl.clear();
        imageCtrl.clear();

        Navigator.pop(context);
      },
    );
  }

  // ✏️ MODIFIER PRODUIT
  void _editProduct(String id, Map<String, dynamic> data) {
    nameCtrl.text = data['name'];
    descCtrl.text = data['description'];
    priceCtrl.text = data['price'].toString();
    imageCtrl.text = data['imageUrl'];
    selectedCategory = data['categoryId'];

    _showProductDialog(
      title: "Modifier le produit",
      onConfirm: () async {
        await db.collection('products').doc(id).update({
          'name': nameCtrl.text.trim(),
          'description': descCtrl.text.trim(),
          'price': double.tryParse(priceCtrl.text) ?? 0.0,
          'imageUrl': imageCtrl.text.trim(),
          'categoryId': selectedCategory,
        });

        Navigator.pop(context);
      },
    );
  }

  // 🗑 SUPPRIMER PRODUIT
  void _deleteProduct(String id) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 60, color: Colors.red),
              const SizedBox(height: 10),
              const Text(
                "Supprimer le produit ?",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Cette action est irréversible.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(child: const Text("Annuler"), onPressed: () => Navigator.pop(context)),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    onPressed: () async {
                      await db.collection('products').doc(id).delete();
                      Navigator.pop(context);
                    },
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

  // 🟢 UI PRINCIPALE
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 6,
        backgroundColor: Colors.green.shade700,
        centerTitle: true,
        title: Row(
          children: const [
            Icon(Icons.fastfood_rounded, color: Colors.white),
            SizedBox(width: 10),
            Text(
              'Gestion des Produits',
              style: TextStyle(fontWeight: FontWeight.bold),
            )
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: Colors.white, size: 28),
            onPressed: _addProduct,
          ),
        ],
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.green.shade50,
              Colors.green.shade100,
              Colors.green.shade50,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: StreamBuilder<QuerySnapshot>(
          stream: db.collection('products').orderBy('name').snapshots(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final products = snap.data!.docs;

            if (products.isEmpty) {
              return const Center(
                child: Text(
                  "Aucun produit disponible",
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: products.length,
              itemBuilder: (context, i) {
                final doc = products[i];
                final data = doc.data() as Map<String, dynamic>;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: Colors.white.withOpacity(0.95),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),

                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),

                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        data['imageUrl'],
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                        const Icon(Icons.image_not_supported, size: 50),
                      ),
                    ),

                    title: Text(
                      data['name'],
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                    ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['description'],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "${data['price']} DT",
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Chip(
                              backgroundColor: Colors.orange.shade100,
                              label: Text(
                                data['categoryId'] ?? "Sans catégorie",
                                style: const TextStyle(color: Colors.orange),
                              ),
                            )
                          ],
                        )
                      ],
                    ),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blueAccent),
                          onPressed: () => _editProduct(doc.id, data),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => _deleteProduct(doc.id),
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
    );
  }
}

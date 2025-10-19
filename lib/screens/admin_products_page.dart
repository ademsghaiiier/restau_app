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

  Future<List<String>> _getCategories() async {
    final snapshot = await db.collection('categories').get();
    return snapshot.docs.map((e) => e['name'].toString()).toList();
  }

  void _showProductDialog({
    required String title,
    required VoidCallback onConfirm,
  }) async {
    final categories = await _getCategories();
    if (categories.isNotEmpty && selectedCategory == null) {
      selectedCategory = categories.first;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _customTextField(controller: nameCtrl, icon: Icons.fastfood, label: 'Nom du produit'),
                  const SizedBox(height: 8),
                  _customTextField(controller: descCtrl, icon: Icons.description, label: 'Description'),
                  const SizedBox(height: 8),
                  _customTextField(controller: priceCtrl, icon: Icons.attach_money, label: 'Prix', isNumber: true),
                  const SizedBox(height: 8),
                  _customTextField(controller: imageCtrl, icon: Icons.image_outlined, label: 'Image URL'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Catégorie',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.category_outlined),
                    ),
                    items: categories.map((cat) {
                      return DropdownMenuItem(value: cat, child: Text(cat));
                    }).toList(),
                    onChanged: (val) => setState(() => selectedCategory = val),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              ElevatedButton.icon(
                onPressed: onConfirm,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Confirmer'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _customTextField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _addProduct() {
    _showProductDialog(
      title: 'Ajouter un produit',
      onConfirm: () async {
        if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty || selectedCategory == null) return;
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

  void _editProduct(String id, Map<String, dynamic> data) {
    nameCtrl.text = data['name'];
    descCtrl.text = data['description'];
    priceCtrl.text = data['price'].toString();
    imageCtrl.text = data['imageUrl'];
    selectedCategory = data['categoryId'];

    _showProductDialog(
      title: 'Modifier le produit',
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

  void _deleteProduct(String id) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Supprimer le produit'),
        content: const Text('Êtes-vous sûr de vouloir supprimer ce produit ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton.icon(
            onPressed: () async {
              await db.collection('products').doc(id).delete();
              Navigator.pop(context);
            },
            icon: const Icon(Icons.delete),
            label: const Text('Supprimer'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.fastfood_rounded, color: Colors.white),
            SizedBox(width: 10),
            Text('Gestion des Produits'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.white),
            onPressed: _addProduct,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: db.collection('products').orderBy('name').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Aucun produit trouvé',
                style: TextStyle(color: Colors.black54),
              ),
            );
          }

          final products = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final doc = products[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      data['imageUrl'],
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.image_not_supported, size: 50),
                    ),
                  ),
                  title: Text(
                    data['name'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['description'] ?? '', style: const TextStyle(color: Colors.black54)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${data['price']} DT',
                              style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Chip(
                            label: Text(data['categoryId'] ?? 'Sans catégorie'),
                            backgroundColor: Colors.orange.shade100,
                            labelStyle: const TextStyle(color: Colors.orange),
                          ),
                        ],
                      ),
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
    );
  }
}

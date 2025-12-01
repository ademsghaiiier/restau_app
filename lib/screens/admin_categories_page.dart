import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminCategoriesPage extends StatefulWidget {
  const AdminCategoriesPage({super.key});

  @override
  State<AdminCategoriesPage> createState() => _AdminCategoriesPageState();
}

class _AdminCategoriesPageState extends State<AdminCategoriesPage> {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController imageUrlCtrl = TextEditingController();
  final TextEditingController orderCtrl = TextEditingController();

  // 🔥 Ajouter catégorie
  void _addCategory() async {
    if (nameCtrl.text.isEmpty || imageUrlCtrl.text.isEmpty) return;

    await db.collection('categories').add({
      'name': nameCtrl.text.trim(),
      'imageUrl': imageUrlCtrl.text.trim(),
      'order': int.tryParse(orderCtrl.text) ?? 1,
    });

    nameCtrl.clear();
    imageUrlCtrl.clear();
    orderCtrl.clear();

    Navigator.pop(context);
  }

  // 🔥 Éditer catégorie
  void _editCategory(String id, Map<String, dynamic> data) {
    nameCtrl.text = data['name'];
    imageUrlCtrl.text = data['imageUrl'];
    orderCtrl.text = data['order'].toString();

    _showCategoryDialog(
      title: "Modifier la catégorie",
      onConfirm: () async {
        await db.collection('categories').doc(id).update({
          'name': nameCtrl.text.trim(),
          'imageUrl': imageUrlCtrl.text.trim(),
          'order': int.tryParse(orderCtrl.text) ?? 1,
        });

        nameCtrl.clear();
        imageUrlCtrl.clear();
        orderCtrl.clear();
        Navigator.pop(context);
      },
    );
  }

  // 🪄 SUPER DIALOG DESIGN
  void _showCategoryDialog({
    required String title,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white.withOpacity(0.95),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  )),

              const SizedBox(height: 15),

              _inputField(
                controller: nameCtrl,
                label: "Nom de la catégorie",
                icon: Icons.category,
              ),

              const SizedBox(height: 10),

              _inputField(
                controller: imageUrlCtrl,
                label: "Image URL",
                icon: Icons.image,
              ),

              const SizedBox(height: 10),

              _inputField(
                controller: orderCtrl,
                label: "Ordre d’affichage",
                icon: Icons.sort,
                isNumber: true,
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    child: const Text("Annuler",
                        style: TextStyle(fontSize: 16)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: onConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 25, vertical: 12),
                    ),
                    child: const Text(
                      "Confirmer",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔥 Dialog de confirmation de suppression
  void _deleteCategory(String id) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 60, color: Colors.red),
              const SizedBox(height: 10),
              const Text(
                "Supprimer cette catégorie ?",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                "Cette action est irréversible.",
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    child: const Text("Annuler"),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () async {
                      await db.collection('categories').doc(id).delete();
                      if (mounted) Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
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
  }

  // 🌟 Widget input field VIP style
  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.green.shade700),
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestion des Catégories"),
        backgroundColor: Colors.green.shade800,
        centerTitle: true,
        elevation: 6,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, size: 28, color: Colors.white),
            onPressed: () => _showCategoryDialog(
              title: "Ajouter une catégorie",
              onConfirm: _addCategory,
            ),
          ),
        ],
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.green.shade50,
              Colors.green.shade100,
              Colors.green.shade200
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: StreamBuilder<QuerySnapshot>(
          stream: db.collection('categories').orderBy('order').snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final categories = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final doc = categories[index];
                final data = doc.data() as Map<String, dynamic>;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOut,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 18),

                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        data['imageUrl'],
                        width: 65,
                        height: 65,
                        fit: BoxFit.cover,
                      ),
                    ),

                    title: Text(
                      data['name'],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Text(
                      "Ordre : ${data['order']}",
                      style:
                      const TextStyle(fontSize: 14, color: Colors.black54),
                    ),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blueAccent),
                          onPressed: () => _editCategory(doc.id, data),
                        ),
                        IconButton(
                          icon:
                          const Icon(Icons.delete_forever, color: Colors.red),
                          onPressed: () => _deleteCategory(doc.id),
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

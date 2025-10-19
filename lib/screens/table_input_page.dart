import 'package:flutter/material.dart';
import '../../main.dart';
import 'categories_page.dart';
import 'admin_login_page.dart'; // ✅ pour accéder à la connexion admin

class TableInputPage extends StatefulWidget {
  const TableInputPage({super.key});

  @override
  State<TableInputPage> createState() => _TableInputPageState();
}

class _TableInputPageState extends State<TableInputPage> {
  final TextEditingController _tableCtrl = TextEditingController();
  String? _errorText;

  void _validateAndContinue() {
    if (_tableCtrl.text.trim().isEmpty) {
      setState(() => _errorText = 'Veuillez entrer un numéro de table');
      return;
    }

    setState(() => _errorText = null);
    currentTable = _tableCtrl.text.trim();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const CategoriesPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 🏪 Logo du restaurant
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.network(
                      'https://static.vecteezy.com/system/resources/previews/052/792/818/non_2x/restaurant-logo-design-vector.jpg',
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Bienvenue 🍽️',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Veuillez entrer votre numéro de table pour continuer',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  const SizedBox(height: 25),

                  // Champ texte
                  TextField(
                    controller: _tableCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Numéro de table',
                      prefixIcon: const Icon(Icons.table_restaurant),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      errorText: _errorText,
                    ),
                  ),
                  const SizedBox(height: 25),

                  // Bouton continuer
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _validateAndContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        padding:
                        const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Continuer ➜',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),
                  const Divider(height: 20, color: Colors.grey),

                  // ✅ Bouton Responsable
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AdminLoginPage()),
                      );
                    },
                    icon: const Icon(Icons.lock_outline),
                    label: const Text(
                      'Responsable',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

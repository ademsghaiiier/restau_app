import 'package:flutter/material.dart';
import '../../main.dart';
import 'categories_page.dart';
import 'admin_login_page.dart';

class TableInputPage extends StatefulWidget {
  const TableInputPage({super.key});

  @override
  State<TableInputPage> createState() => _TableInputPageState();
}

class _TableInputPageState extends State<TableInputPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _tableCtrl = TextEditingController();
  String? _errorText;

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    // ✨ Petite animation de fade-in
    _fadeCtrl =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _tableCtrl.dispose();
    super.dispose();
  }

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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF4CAF50),
              Color(0xFF2E7D32),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  color: Colors.white.withOpacity(0.1),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                  // effet glass
                  backgroundBlendMode: BlendMode.overlay,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 🏪 Logo du restaurant
                    ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.network(
                        'https://static.vecteezy.com/system/resources/previews/052/792/818/non_2x/restaurant-logo-design-vector.jpg',
                        width: 130,
                        height: 130,
                        fit: BoxFit.cover,
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      'Bienvenue 🍽️',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Veuillez entrer votre numéro de table pour continuer',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Champ texte
                    TextField(
                      controller: _tableCtrl,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.15),
                        labelText: 'Numéro de table',
                        labelStyle: const TextStyle(color: Colors.white),
                        prefixIcon:
                        const Icon(Icons.table_restaurant, color: Colors.white),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Colors.white),
                        ),
                        errorText: _errorText,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // 🎯 Bouton Continuer
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _validateAndContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF2E7D32),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Continuer ➜',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Séparateur
                    Divider(color: Colors.white.withOpacity(0.4)),

                    const SizedBox(height: 10),

                    // 🔐 Bouton Responsable
                    TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AdminLoginPage()),
                        );
                      },
                      icon: const Icon(Icons.lock_outline, color: Colors.white),
                      label: const Text(
                        'Responsable',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

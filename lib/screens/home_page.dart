import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/transitions.dart';
import 'categories_page.dart';
import 'admin_login_page.dart';
import 'table_input_page.dart';
import 'review_page.dart';
import '../providers/theme_provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);

    return Scaffold(
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              theme.isDarkMode ? Icons.dark_mode : Icons.light_mode,
              color: Colors.white,
              size: 28,
            ),
            onPressed: () => theme.toggleTheme(),
          ),
          const SizedBox(width: 10),
        ],
      ),

      body: Stack(
        children: [
          // 🌆 BACKGROUND IMAGE WITH OVERLAY
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: NetworkImage(
                  "https://images.pexels.com/photos/262978/pexels-photo-262978.jpeg",
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // DARK OVERLAY
          Container(
            color: Colors.black.withOpacity(theme.isDarkMode ? 0.55 : 0.40),
          ),

          // BODY CONTENT
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 🔥 LOGO WITH GLOW EFFECT
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.amber.withOpacity(0.6),
                            blurRadius: 35,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 85,
                        backgroundImage: const NetworkImage(
                          'https://static.vecteezy.com/system/resources/previews/052/792/818/non_2x/restaurant-logo-design-vector.jpg',
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // 🍽️ RESTAURANT TITLE
                    Text(
                      "Restaurant App",
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
                        shadows: [
                          Shadow(
                            blurRadius: 10,
                            color: Colors.black.withOpacity(0.6),
                          )
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "Le goût, la qualité et la rapidité 🍽️",
                      style: TextStyle(
                        fontSize: 17,
                        color: Colors.white.withOpacity(0.85),
                        fontStyle: FontStyle.italic,
                      ),
                    ),

                    const SizedBox(height: 55),

                    // 🌟 CLIENT BUTTON
                    _proButton(
                      context: context,
                      icon: Icons.restaurant_menu,
                      label: "Espace Client",
                      color: Colors.greenAccent,
                      onPressed: () {
                        Navigator.push(
                          context,
                          FadePageRoute(page: const TableInputPage()),
                        );
                      },
                    ),

                    const SizedBox(height: 18),

                    // 🔐 RESPONSABLE BUTTON
                    _proButton(
                      context: context,
                      icon: Icons.lock_outline,
                      label: "Espace Responsable",
                      color: Colors.orangeAccent,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AdminLoginPage(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 18),

                    // ⭐ AVIS BUTTON
                    _proButton(
                      context: context,
                      icon: Icons.star_rate_rounded,
                      label: "Donner votre Avis",
                      color: Colors.blueAccent,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ReviewPage(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 50),

                    // FOOTER
                    Text(
                      "© 2025 Groupe 5 - Mini Projet Flutter",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🌟 PRO BUTTON WIDGET
  Widget _proButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.12),
          foregroundColor: Colors.white,
          shadowColor: Colors.black,
          elevation: 12,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(35),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 26, color: color),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

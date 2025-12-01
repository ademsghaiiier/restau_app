import 'package:flutter/material.dart';
import 'admin_orders_page.dart';
import 'admin_categories_page.dart';
import 'admin_products_page.dart';
import 'admin_stats_page.dart';
import 'admin_reviews_page.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  Widget _dashboardCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color color,
    required Widget page,
  }) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => page),
      ),
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(
            colors: [
              color.withOpacity(0.90),
              color.withOpacity(0.55),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.15),
                ),
                child: Icon(icon, size: 48, color: Colors.white),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,

      // 🎉 AppBar premium fixé sans overflow
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
              onPressed: () => Navigator.pop(context),
            ),
            const SizedBox(width: 10),
            Image.network(
              'https://static.vecteezy.com/system/resources/previews/052/792/818/non_2x/restaurant-logo-design-vector.jpg',
              height: 40,
            ),
            const SizedBox(width: 12),
            const Text(
              'Espace Responsable',
              style: TextStyle(
                fontSize: 22,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),

      body: Container(
        width: size.width,
        height: size.height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1D976C),
              Color(0xFF2E7D32),
              Color(0xFF093028),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        // ⛑ Ajout pour éviter tout overflow
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,

                    // 🔥 Ratio auto-adapté selon écran
                    childAspectRatio: size.width / (size.height / 1.9),

                    children: [
                      _dashboardCard(
                        context: context,
                        icon: Icons.inventory_2_rounded,
                        title: '📦 Commandes',
                        color: Colors.orangeAccent,
                        page: const AdminOrdersPage(),
                      ),
                      _dashboardCard(
                        context: context,
                        icon: Icons.category_rounded,
                        title: '📂 Catégories',
                        color: Colors.blueAccent,
                        page: const AdminCategoriesPage(),
                      ),
                      _dashboardCard(
                        context: context,
                        icon: Icons.fastfood_rounded,
                        title: '🍔 Produits',
                        color: Colors.green,
                        page: const AdminProductsPage(),
                      ),
                      _dashboardCard(
                        context: context,
                        icon: Icons.bar_chart_rounded,
                        title: '📊 Statistiques',
                        color: Colors.purpleAccent,
                        page: const AdminStatsPage(),
                      ),
                      _dashboardCard(
                        context: context,
                        icon: Icons.rate_review_rounded,
                        title: '⭐ Avis Clients',
                        color: Colors.blueGrey,
                        page: const AdminReviewsPage(),
                      ),
                    ],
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

import 'package:flutter/material.dart';
import 'admin_orders_page.dart';
import 'admin_categories_page.dart';
import 'admin_products_page.dart';
import 'admin_stats_page.dart';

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
      borderRadius: BorderRadius.circular(16),
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.9), color.withOpacity(0.6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: Colors.white),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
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
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        centerTitle: true,
        elevation: 4,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.network(
              'https://static.vecteezy.com/system/resources/previews/052/792/818/non_2x/restaurant-logo-design-vector.jpg',
              height: 30,
            ),
            const SizedBox(width: 10),
            const Text(
              'Espace Responsable',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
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
          ],
        ),
      ),
    );
  }
}

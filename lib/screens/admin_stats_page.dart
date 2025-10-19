import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class AdminStatsPage extends StatefulWidget {
  const AdminStatsPage({super.key});

  @override
  State<AdminStatsPage> createState() => _AdminStatsPageState();
}

class _AdminStatsPageState extends State<AdminStatsPage> {
  final db = FirebaseFirestore.instance;

  int totalOrders = 0;
  double totalSales = 0;
  Map<String, int> statusCount = {"en attente": 0, "validée": 0, "livrée": 0};
  Map<String, double> dailySales = {};

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final snapshot = await db.collection('orders').get();
    int orders = snapshot.docs.length;
    double sales = 0;

    Map<String, int> statusTemp = {"en attente": 0, "validée": 0, "livrée": 0};
    Map<String, double> salesPerDay = {};

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final total = (data['total'] ?? 0).toDouble();
      final status = data['status'] ?? 'en attente';
      final dateStr = data['date'] ?? '';
      String day = dateStr.split(' ').first;

      sales += total;
      if (statusTemp.containsKey(status)) {
        statusTemp[status] = statusTemp[status]! + 1;
      }
      salesPerDay[day] = (salesPerDay[day] ?? 0) + total;
    }

    setState(() {
      totalOrders = orders;
      totalSales = sales;
      statusCount = statusTemp;
      dailySales = salesPerDay;
    });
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
            const Text('Statistiques des ventes'),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 🔢 Chiffres clés
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statCard('Commandes', totalOrders.toString(), Colors.orange),
                  _statCard('Ventes (DT)', totalSales.toStringAsFixed(2), Colors.green),
                ],
              ),
              const SizedBox(height: 20),

              // 🥧 Graphique camembert (fl_chart)
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('Répartition des commandes',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 220,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 4,
                            centerSpaceRadius: 40,
                            sections: [
                              _pieSection('en attente', statusCount['en attente']!, Colors.orange),
                              _pieSection('validée', statusCount['validée']!, Colors.blue),
                              _pieSection('livrée', statusCount['livrée']!, Colors.green),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 📊 Graphique barres (ventes par jour)
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text('Ventes par jour',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 240,
                        child: BarChart(
                          BarChartData(
                            borderData: FlBorderData(show: false),
                            gridData: const FlGridData(show: false),
                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 28,
                                  getTitlesWidget: (value, meta) {
                                    final keys = dailySales.keys.toList();
                                    if (value.toInt() < keys.length) {
                                      return Text(keys[value.toInt()],
                                          style: const TextStyle(fontSize: 10));
                                    }
                                    return const SizedBox();
                                  },
                                ),
                              ),
                            ),
                            barGroups: dailySales.entries
                                .toList()
                                .asMap()
                                .entries
                                .map((e) => BarChartGroupData(
                              x: e.key,
                              barRods: [
                                BarChartRodData(
                                  toY: e.value.value,
                                  color: Colors.green,
                                  width: 18,
                                  borderRadius: BorderRadius.circular(4),
                                )
                              ],
                            ))
                                .toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PieChartSectionData _pieSection(String label, int value, Color color) {
    final total = statusCount.values.fold<int>(0, (a, b) => a + b);
    final percentage = total == 0 ? 0 : (value / total * 100);
    return PieChartSectionData(
      color: color,
      value: value.toDouble(),
      title: '${percentage.toStringAsFixed(1)}%',
      radius: 60,
      titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    );
  }

  Widget _statCard(String title, String value, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.9), color.withOpacity(0.6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 8),
            Text(value,
                style: const TextStyle(
                    color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

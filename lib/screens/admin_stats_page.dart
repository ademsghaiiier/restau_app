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
      statusTemp[status] = (statusTemp[status] ?? 0) + 1;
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
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade800, Colors.green.shade500, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadStats,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  // 🔵 HEADER PREMIUM FIXÉ (plus aucun overflow)
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                        onPressed: () => Navigator.pop(context),
                      ),

                      Expanded(
                        child: Column(
                          children: const [
                            Icon(Icons.bar_chart_rounded,
                                color: Colors.white, size: 40),
                            SizedBox(height: 5),
                            Text(
                              "Statistiques des Ventes",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  // 📌 KEY NUMBERS CARDS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statCard(
                        'Commandes',
                        totalOrders.toString(),
                        Colors.orangeAccent,
                        Icons.shopping_bag_rounded,
                      ),
                      _statCard(
                        'Total (DT)',
                        totalSales.toStringAsFixed(2),
                        Colors.greenAccent.shade400,
                        Icons.payments_rounded,
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // 🥧 PIE CHART
                  _sectionTitle("Répartition des Commandes"),
                  const SizedBox(height: 10),

                  _chartContainer(
                    PieChart(
                      PieChartData(
                        sectionsSpace: 4,
                        centerSpaceRadius: 40,
                        sections: [
                          _pieSection("en attente", statusCount['en attente']!, Colors.orangeAccent),
                          _pieSection("validée", statusCount['validée']!, Colors.blueAccent),
                          _pieSection("livrée", statusCount['livrée']!, Colors.green),
                        ],
                      ),
                    ),
                    height: 260,
                  ),

                  const SizedBox(height: 30),

                  // 📊 BAR CHART
                  _sectionTitle("Ventes par jour"),
                  const SizedBox(height: 10),

                  _chartContainer(
                    BarChart(
                      BarChartData(
                        borderData: FlBorderData(show: false),
                        gridData: const FlGridData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: true)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 32,
                              getTitlesWidget: (value, meta) {
                                final keys = dailySales.keys.toList();
                                if (value.toInt() < keys.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      DateFormat("dd/MM")
                                          .format(DateTime.parse(keys[value.toInt()])),
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  );
                                }
                                return const SizedBox();
                              },
                            ),
                          ),
                        ),
                        barGroups: dailySales.entries.toList().asMap().entries.map(
                              (e) {
                            return BarChartGroupData(
                              x: e.key,
                              barRods: [
                                BarChartRodData(
                                  toY: e.value.value,
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.green.shade700,
                                      Colors.greenAccent.shade400
                                    ],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                                  width: 18,
                                  borderRadius: BorderRadius.circular(6),
                                )
                              ],
                            );
                          },
                        ).toList(),
                      ),
                    ),
                    height: 260,
                  ),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🎨 TITLE STYLE
  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
          fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
    );
  }

  // 🧊 CHART CONTAINER
  Widget _chartContainer(Widget chart, {double height = 250}) {
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: chart,
    );
  }

  // ⭐ PIE CHART SECTION
  PieChartSectionData _pieSection(String label, int value, Color color) {
    final total = statusCount.values.fold<int>(0, (a, b) => a + b);
    final percentage = total == 0 ? 0 : (value / total * 100);

    return PieChartSectionData(
      color: color,
      value: value.toDouble(),
      radius: 55,
      title: '${percentage.toStringAsFixed(1)}%',
      titleStyle: const TextStyle(
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // 📌 KEY CARD
  Widget _statCard(String title, String value, Color color, IconData icon) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(18),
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
            Icon(icon, color: Colors.white, size: 35),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

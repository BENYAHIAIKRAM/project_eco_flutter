import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'admin_list.dart';
import 'admin_orders.dart';
import 'auth_service.dart';
import 'services/admin_api.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  // THEME
  static const green = Color(0xFF0F3D2E);
  static const sage = Color(0xFF52796F);
  static const lightGreen = Color(0xFFCAD8C5);
  static const background = Color(0xFFF2F5EF);
  static const border = Color(0xFFE1E8DD);

  static const statuses = [
    'Confirmée',
    'En préparation',
    'Expédiée',
    'Livrée',
    'Annulée',
  ];

  static const shortLabels = ['Conf.', 'Prépa.', 'Expéd.', 'Livr.', 'Annul.'];

  static const statusColors = [
    Color(0xFF0F3D2E),
    Color(0xFF52796F),
    Color(0xFF84A98C),
    Color(0xFFB5C99A),
    Color(0xFFC97B63), // annulée : se distingue des autres
  ];

  int productsCount = 0;
  int categoriesCount = 0;
  List ordersData = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    if (mounted) setState(() => loading = true);

    try {
      final results = await Future.wait([
        send('GET', '/products'),
        send('GET', '/categories'),
        send('GET', '/admin/orders'),
      ]);

      if (!mounted) return;

      final products = results[0];
      final categories = results[1];
      final orders = results[2];

      setState(() {
        productsCount = products is List ? products.length : 0;
        categoriesCount = categories is List ? categories.length : 0;
        ordersData = orders is List ? orders : [];
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de chargement : $e')),
      );
    }
  }

  int countOf(String status) =>
      ordersData.where((o) => o['status'] == status).length;

  int selectedPage = 0;

  void openPage(int page) {
    setState(() {
      selectedPage = page;
    });

    if (page == 0) {
      loadStatistics();
    }
  }

  // ---------------- NAVBAR (UNE SEULE LIGNE) ----------------

  Widget navItem(
      String title,
      IconData icon,
      bool compact, {
        bool active = false,
        VoidCallback? onTap,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Tooltip(
        message: title,
        child: Material(
          color: active ? Colors.white.withOpacity(0.16) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 14,
                vertical: 10,
              ),
              child: Row(
                children: [
                  Icon(icon, size: 19, color: Colors.white),
                  if (!compact) ...[
                    const SizedBox(width: 7),
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget navbar() {
    final width = MediaQuery.of(context).size.width;
    final compact = width < 900;

    return AppBar(
      backgroundColor: green,
      foregroundColor: Colors.white,
      toolbarHeight: 68,
      automaticallyImplyLeading: false,
      titleSpacing: 12,
      title: Row(
        children: [
          const Icon(Icons.spa, color: lightGreen),
          if (width >= 600) ...[
            const SizedBox(width: 8),
            const Text(
              'Skin Care',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  navItem(
                    'Tableau de bord',
                    Icons.dashboard_outlined,
                    compact,
                    active: selectedPage == 0,
                    onTap: () => openPage(0),
                  ),

                  navItem(
                    'Produits',
                    Icons.inventory_2_outlined,
                    compact,
                    active: selectedPage == 1,
                    onTap: () => openPage(1),
                  ),

                  navItem(
                    'Catégories',
                    Icons.category_outlined,
                    compact,
                    active: selectedPage == 2,
                    onTap: () => openPage(2),
                  ),

                  navItem(
                    'Commandes',
                    Icons.shopping_bag_outlined,
                    compact,
                    active: selectedPage == 3,
                    onTap: () => openPage(3),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Actualiser',
          onPressed: loadStatistics,
          icon: const Icon(Icons.refresh),
        ),
        IconButton(
          tooltip: 'Déconnexion',
          onPressed: () => AuthService().logout(),
          icon: const Icon(Icons.logout),
        ),
        const SizedBox(width: 6),
      ],
    );
  }

  // ---------------- COMPOSANTS ----------------

  BoxDecoration get boxStyle => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: border),
  );

  Widget statCard(String title, int value, IconData icon, Color accent) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: boxStyle,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loading ? '...' : '$value',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),
                Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: sage),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget panel(String title, Widget child) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: boxStyle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: green,
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget donutChart() {
    final counts = statuses.map(countOf).toList();
    final total = counts.fold<int>(0, (a, b) => a + b);

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: total == 0
              ? const Center(
            child: Text('Aucune commande', style: TextStyle(color: sage)),
          )
              : Stack(
            alignment: Alignment.center,
            children: [
              Text(
                '$total\ntotal',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 58,
                  sections: List.generate(
                    statuses.length,
                        (i) => PieChartSectionData(
                      value: counts[i].toDouble(),
                      color: statusColors[i],
                      radius: 26,
                      showTitle: false,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(
          statuses.length,
              (i) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                CircleAvatar(radius: 5, backgroundColor: statusColors[i]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    statuses[i],
                    style: const TextStyle(fontSize: 13, color: sage),
                  ),
                ),
                Text(
                  '${counts[i]}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }


  Widget barChart() {
    final now = DateTime.now();

    // Les 6 derniers mois
    final months = List.generate(6, (i) {
      return DateTime(now.year, now.month - 5 + i);
    });

    final monthLabels = [
      'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin',
      'Juil', 'Août', 'Sep', 'Oct', 'Nov', 'Déc'
    ];

    // Calcul du chiffre d'affaires par mois
    final revenues = months.map((month) {
      double total = 0;

      for (final order in ordersData) {
        final createdAt = DateTime.tryParse(
          order['createdAt']?.toString() ?? '',
        );

        if (createdAt != null &&
            createdAt.year == month.year &&
            createdAt.month == month.month &&
            order['status'] != 'Annulée') {
          total += (order['total'] as num?)?.toDouble() ?? 0;
        }
      }

      return total;
    }).toList();

    final maxRevenue = revenues.fold<double>(
      0,
          (a, b) => a > b ? a : b,
    );

    final interval = maxRevenue <= 0 ? 100.0 : maxRevenue / 4;
    final maxY = maxRevenue <= 0 ? 100.0 : maxRevenue * 1.2;

    return SizedBox(
      height: 320,
      child: BarChart(
        BarChartData(
          minY: 0,
          maxY: maxY,

          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: interval,
            getDrawingHorizontalLine: (value) {
              return const FlLine(
                color: border,
                strokeWidth: 1,
              );
            },
          ),

          borderData: FlBorderData(show: false),

          barGroups: List.generate(6, (i) {
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: revenues[i],
                  color: sage,
                  width: 25,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(7),
                  ),
                ),
              ],
            );
          }),

          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),

            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 48,
                interval: interval,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toStringAsFixed(0),
                    style: const TextStyle(
                      fontSize: 10,
                      color: sage,
                    ),
                  );
                },
              ),
            ),

            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();

                  if (index < 0 || index >= months.length) {
                    return const SizedBox();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      monthLabels[months[index].month - 1],
                      style: const TextStyle(
                        fontSize: 11,
                        color: sage,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${rod.toY.toStringAsFixed(2)} DH',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }


  // ---------------- PAGE ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: navbar(),
      body: IndexedStack(
        index: selectedPage,
        children: [
          // PAGE 1 : TABLEAU DE BORD
          RefreshIndicator(
            color: green,
            onRefresh: loadStatistics,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: LayoutBuilder(builder: (context, box) {
                      final wide = box.maxWidth >= 800;
                      final columns = wide ? 4 : 2;
                      final cardWidth =
                          (box.maxWidth - 12 * (columns - 1)) / columns;

                      final cards = [
                        statCard('Produits', productsCount, Icons.spa, green),
                        statCard(
                            'Catégories', categoriesCount, Icons.category, sage),
                        statCard(
                            'Commandes',
                            ordersData.length,
                            Icons.shopping_bag,
                            const Color(0xFF5E8C6A)),
                        statCard(
                            'En attente',
                            countOf('Confirmée'),
                            Icons.pending_actions,
                            const Color(0xFFB7791F)),
                      ];

                      final donut =
                      panel('Répartition des commandes', donutChart());

                      final bars =
                      panel('Évolution du chiffre d’affaires', barChart());

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Bannière de bienvenue
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: lightGreen,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Bienvenue, Administrateur !',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: green,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Voici un aperçu de votre boutique.',
                                  style: TextStyle(
                                    color: green,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Cartes statistiques
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: cards
                                .map((c) => SizedBox(
                              width: cardWidth,
                              height: 92,
                              child: c,
                            ))
                                .toList(),
                          ),

                          const SizedBox(height: 16),

                          // Graphiques
                          if (wide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 2, child: donut),
                                const SizedBox(width: 16),
                                Expanded(flex: 3, child: bars),
                              ],
                            )
                          else ...[
                            donut,
                            const SizedBox(height: 16),
                            bars,
                          ],
                        ],
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),

          // PAGE 2 : PRODUITS
          const AdminList('products'),

          // PAGE 3 : CATÉGORIES
          const AdminList('categories'),

          // PAGE 4 : COMMANDES
          const AdminOrders(),
        ],
      ),
    );
  }
}
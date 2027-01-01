import 'package:flutter/material.dart';
import 'services/order_api.dart';

const _green = Color(0xFF0F3D2E);
const _sage = Color(0xFF52796F);
const _light = Color(0xFFCAD8C5);
const _bg = Color(0xFFF2F5EF);
const _gold = Color(0xFF8A6A25);
const _red = Color(0xFFB4533C);

const _steps = ['Confirmée', 'En préparation', 'Expédiée', 'Livrée'];

const _icons = [
  Icons.check_circle_outline,
  Icons.inventory_2_outlined,
  Icons.local_shipping_outlined,
  Icons.home_outlined,
];

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late Future<List<dynamic>> ordersFuture;
  String filter = 'Toutes';

  @override
  void initState() {
    super.initState();
    ordersFuture = OrderApi.fetchOrders();
  }

  Future<void> refreshOrders() async {
    final next = OrderApi.fetchOrders();
    setState(() => ordersFuture = next);
    await next;
  }

  DateTime dateOf(dynamic order) =>
      DateTime.tryParse(order['createdAt']?.toString() ?? '') ??
          DateTime(1970);

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _bg,
      child: FutureBuilder<List<dynamic>>(
        future: ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: _green),
            );
          }

          if (snapshot.hasError) {
            return emptyState(
              Icons.cloud_off_outlined,
              'Impossible de charger vos commandes.\n${snapshot.error}',
            );
          }

          final orders = [...?snapshot.data]
            ..sort((a, b) => dateOf(b).compareTo(dateOf(a)));

          final visible = filter == 'Toutes'
              ? orders
              : orders.where((o) => o['status'] == filter).toList();

          return SizedBox(
            width: double.infinity,
            child: RefreshIndicator(
              color: _green,
              onRefresh: refreshOrders,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  header(orders.length),
                  const SizedBox(height: 12),
                  filterBar(),
                  const SizedBox(height: 12),
                  if (visible.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 60),
                      child: emptyState(
                        Icons.shopping_bag_outlined,
                        orders.isEmpty
                            ? 'Vous n’avez pas encore de commandes.'
                            : 'Aucune commande « $filter ».',
                      ),
                    ),
                  for (final order in visible)
                    orderCard(Map<String, dynamic>.from(order)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget header(int count) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [_green, _sage]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mes commandes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text('$count commande(s)',
                    style: const TextStyle(color: _light)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Actualiser',
            onPressed: refreshOrders,
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget filterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final name in ['Toutes', ..._steps, 'Annulée'])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(name),
                selected: filter == name,
                showCheckmark: false,
                selectedColor: _green,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: filter == name ? Colors.white : _sage,
                ),
                onSelected: (_) => setState(() => filter = name),
              ),
            ),
        ],
      ),
    );
  }

  Widget emptyState(IconData icon, String text) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: _sage),
          const SizedBox(height: 12),
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _sage)),
          TextButton(
            onPressed: refreshOrders,
            child: const Text('Actualiser', style: TextStyle(color: _green)),
          ),
        ],
      ),
    );
  }

  // Suivi visuel de la commande
  Widget tracker(String status) {
    final current = _steps.indexOf(status);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _steps.length; i++)
          Expanded(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: i <= current ? _green : _bg,
                  child: Icon(_icons[i],
                      size: 18,
                      color: i <= current ? Colors.white : _sage),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 4,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  color: i <= current ? _green : _light,
                ),
                const SizedBox(height: 6),
                Text(
                  _steps[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    color: _green,
                    fontWeight:
                    i == current ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget orderCard(Map<String, dynamic> order) {
    final items = List<dynamic>.from(order['items'] ?? []);
    final total = (order['total'] as num?)?.toDouble() ?? 0;
    final status = order['status']?.toString() ?? 'Inconnue';
    final date = DateTime.tryParse(order['createdAt']?.toString() ?? '')
        ?.toLocal();

    // Numéro stable, tiré de l'identifiant
    final id = '${order['id'] ?? order['_id'] ?? ''}';
    final number =
    id.length > 6 ? id.substring(id.length - 6).toUpperCase() : id;

    final dateText = date == null
        ? 'Date non disponible'
        : '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';

    final color = status == 'Annulée' ? _red : _green;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Commande #$number',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _green,
                      ),
                    ),
                    Text(dateText,
                        style: const TextStyle(fontSize: 12, color: _sage)),
                  ],
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (_steps.contains(status)) ...[
            const SizedBox(height: 16),
            tracker(status),
          ],
          const SizedBox(height: 8),
          // Détails repliables
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              iconColor: _green,
              textColor: _green,
              title: Text('${items.length} article(s)',
                  style: const TextStyle(fontSize: 14)),
              children: [for (final item in items) itemRow(item)],
            ),
          ),
          const Divider(color: _light),
          Row(
            children: [
              const Expanded(
                child: Text('Total',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              Text(
                '${total.toStringAsFixed(2)} DH',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: _gold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget itemRow(dynamic item) {
    final product = Map<String, dynamic>.from(item);
    final quantity = (product['quantity'] as num?)?.toInt() ?? 0;
    final price = (product['price'] as num?)?.toDouble() ?? 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: _bg,
            child: Text('x$quantity',
                style: const TextStyle(fontSize: 11, color: _green)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(product['name']?.toString() ?? '')),
          Text(
            '${(price * quantity).toStringAsFixed(2)} DH',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
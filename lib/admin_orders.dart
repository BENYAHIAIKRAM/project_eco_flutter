
import 'package:flutter/material.dart';
import 'services/admin_api.dart';

class AdminOrders extends StatefulWidget {
  const AdminOrders({super.key});

  @override
  State<AdminOrders> createState() => _AdminOrdersState();
}

class _AdminOrdersState extends State<AdminOrders> {
  List orders = [];
  bool loading = true;

  final List<String> statuses = [
    'Confirmée',
    'En préparation',
    'Expédiée',
    'Livrée',
    'Annulée',
  ];

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      final data = await send('GET', '/admin/orders');

      if (!mounted) return;

      setState(() {
        orders = List.from(data);

        orders.sort((a, b) {
          final dateA = DateTime.tryParse(
            a['createdAt']?.toString() ?? '',
          );
          final dateB = DateTime.tryParse(
            b['createdAt']?.toString() ?? '',
          );

          if (dateA == null) return 1;
          if (dateB == null) return -1;

          return dateB.compareTo(dateA);
        });

        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  Future<void> updateStatus(
      String id,
      String status,
      ) async {
    try {
      await send(
        'PUT',
        '/admin/orders/$id',
        {'status': status},
      );

      if (!mounted) return;

      setState(() {
        final index = orders.indexWhere(
              (order) => order['id'].toString() == id,
        );

        if (index != -1) {
          orders[index]['status'] = status;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Statut modifié avec succès'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Livrée':
        return Colors.green;
      case 'Annulée':
        return Colors.red;
      case 'Expédiée':
        return Colors.blue;
      case 'En préparation':
        return Colors.orange;
      default:
        return Colors.teal;
    }
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Date inconnue';

    try {
      final date = DateTime.parse(value.toString()).toLocal();
      return '${date.day}/${date.month}/${date.year} '
          '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return value.toString();
    }
  }

  Widget orderCard(Map order) {
    final status = order['status']?.toString() ?? 'Confirmée';
    final items = (order['items'] as List?) ?? [];

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ExpansionTile(
        leading: const CircleAvatar(
          child: Icon(Icons.shopping_bag),
        ),
        title: Text(
          'Commande #${order['id'].toString().substring(
            0,
            order['id'].toString().length > 8 ? 8 : order['id'].toString().length,
          )}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Client : ${order['uid'] ?? 'Inconnu'}'),
            Text('Total : ${order['total'] ?? 0} DH'),
            Text('Date : ${formatDate(order['createdAt'])}'),
            const SizedBox(height: 5),
            Text(
              status,
              style: TextStyle(
                color: statusColor(status),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        children: [
          const Divider(),

          const Padding(
            padding: EdgeInsets.all(12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Produits commandés',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),

          ...items.map((item) {
            return ListTile(
              title: Text(item['name']?.toString() ?? 'Produit'),
              subtitle: Text(
                '${item['quantity']} × ${item['price']} DH',
              ),
              trailing: Text(
                '${(item['quantity'] as num) * (item['price'] as num)} DH',
              ),
            );
          }),

          const Divider(),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Modifier le statut',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: statuses.contains(status) ? status : null,                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Statut de la commande',
                  ),
                  items: statuses.map((value) {
                    return DropdownMenuItem(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      updateStatus(order['id'].toString(), value);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des commandes'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() => loading = true);
              loadOrders();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
          ? const Center(
        child: Text('Aucune commande disponible'),
      )
          : RefreshIndicator(
        onRefresh: loadOrders,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Total des commandes : ${orders.length}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...orders.map((order) => orderCard(order)),
          ],
        ),
      ),
    );
  }
}

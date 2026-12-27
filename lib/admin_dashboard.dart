import 'package:flutter/material.dart';
import 'admin_list.dart';
import 'auth_service.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  Widget card(BuildContext context, IconData icon, String title, Widget page) =>
      Card(
        child: ListTile(
          contentPadding: const EdgeInsets.all(20),
          leading: Icon(icon, size: 40),
          title: Text(title),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => page)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard admin'), actions: [
        IconButton(
            onPressed: () => AuthService().logout(),
            icon: const Icon(Icons.logout)),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        card(context, Icons.spa, 'Gestion des produits',
            const AdminList('products')),
        card(context, Icons.category, 'Gestion des catégories',
            const AdminList('categories')),
      ]),
    );
  }
}
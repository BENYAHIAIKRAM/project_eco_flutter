import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'auth_service.dart';
import 'cart_screen.dart';
import 'product.dart';
import 'products_screen.dart';
import 'profile_screen.dart';

const categories = {
  'Nettoyants': 'nettoyant',
  'Crèmes': 'creme',
  'Sérums': 'serum',
  'Solaires': 'solaire',
};

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;
  String category = 'Tous';

  void open(int page, [String selected = 'Tous']) => setState(() {
    index = page;
    category = selected;
  });

  Widget title(String text) => Text(text,
      style: GoogleFonts.playfairDisplay(
          fontSize: 24, color: const Color(0xFF0F3D2E)));

  Widget home() {
    return CustomScrollView(slivers: [
      SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverList.list(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(children: [
              photo('banner', width: double.infinity, height: 340),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xE60F3D2E)]),
                  ),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 24,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Révélez l’éclat de votre peau',
                          style: GoogleFonts.playfairDisplay(
                              fontSize: 30, color: Colors.white)),
                      const SizedBox(height: 16),
                      FilledButton(
                        style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF0F3D2E)),
                        onPressed: () => open(1),
                        child: const Text('Découvrir la boutique'),
                      ),
                    ]),
              ),
            ]),
          ),
          const SizedBox(height: 28),
          title('Catégories'),
          const SizedBox(height: 14),
          Row(children: [
            for (final c in categories.entries)
              Expanded(
                child: InkWell(
                  onTap: () => open(1, c.key),
                  child: Column(children: [
                    ClipOval(child: photo(c.value, width: 68, height: 68)),
                    const SizedBox(height: 8),
                    Text(c.key, style: const TextStyle(fontSize: 12)),
                  ]),
                ),
              ),
          ]),
          const SizedBox(height: 28),
          title('Notre sélection'),
        ]),
      ),
      ProductGrid([for (final i in [0, 6, 11, 16, 2, 8]) products[i]]),
    ]);
  }

  Widget menu(IconData icon, String text, VoidCallback action) => ListTile(
    leading: Icon(icon, color: const Color(0xFF0F3D2E)),
    title: Text(text),
    onTap: () {
      Navigator.pop(context);
      action();
    },
  );

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final pages = [
      home(),
      ProductsScreen(key: ValueKey(category), initialCategory: category),
      const CartScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: title('Skin Care'),
        actions: [
          IconButton(
              tooltip: 'Panier',
              onPressed: () => open(2),
              icon: const Icon(Icons.shopping_bag_outlined)),
        ],
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: ListView(padding: EdgeInsets.zero, children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF0F3D2E)),
            accountName: Text(user?.displayName ?? ''),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.spa, color: Color(0xFF0F3D2E), size: 36)),
          ),
          menu(Icons.home_outlined, 'Accueil', () => open(0)),
          menu(Icons.storefront_outlined, 'Boutique', () => open(1)),
          for (final c in categories.keys)
            menu(Icons.eco_outlined, c, () => open(1, c)),
          const Divider(),
          menu(Icons.shopping_bag_outlined, 'Mon panier', () => open(2)),
          menu(Icons.person_outline, 'Mon profil', () => open(3)),
          menu(Icons.logout, 'Se déconnecter', () => AuthService().logout()),
        ]),
      ),
      body: pages[index],
      bottomNavigationBar: ValueListenableBuilder(
        valueListenable: cart,
        builder: (context, items, _) {
          final count = items.values.fold<int>(0, (a, b) => a + b);
          return NavigationBar(
            selectedIndex: index,
            onDestinationSelected: open,
            destinations: [
              const NavigationDestination(
                  icon: Icon(Icons.home_outlined), label: 'Accueil'),
              const NavigationDestination(
                  icon: Icon(Icons.storefront_outlined), label: 'Boutique'),
              NavigationDestination(
                  icon: Badge(
                      isLabelVisible: count > 0,
                      label: Text('$count'),
                      child: const Icon(Icons.shopping_bag_outlined)),
                  label: 'Panier'),
              const NavigationDestination(
                  icon: Icon(Icons.person_outline), label: 'Profil'),
            ],
          );
        },
      ),
    );
  }
}
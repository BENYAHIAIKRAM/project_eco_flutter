
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'product.dart';
import 'services/product_api.dart';
import 'services/cart_api.dart';
import 'services/favorite_api.dart';
Future<void> addToCart(BuildContext context, Product p) async {
  try {
    await CartApi.addToCart(p);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('${p.name} ajouté au panier'),
        ),
      );
  } catch (e) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Erreur : $e'),
      ),
    );
  }
}


class ProductGrid extends StatefulWidget {
  final List<Product> list;

  const ProductGrid(this.list, {super.key});

  @override
  State<ProductGrid> createState() => _ProductGridState();
}

class _ProductGridState extends State<ProductGrid> {
  Set<String> favoriteIds = {};
  bool loadingFavorites = true;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      final favorites = await FavoriteApi.fetchFavorites();

      if (!mounted) return;

      setState(() {
        favoriteIds = favorites.map((p) => p.id.toString()).toSet();
        loadingFavorites = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loadingFavorites = false);
      debugPrint('Erreur favoris : $e');
    }
  }

  Future<void> toggleFavorite(Product p) async {
    final id = p.id.toString();
    final isFavorite = favoriteIds.contains(id);

    try {
      if (isFavorite) {
        await FavoriteApi.removeFavorite(id);
      } else {
        await FavoriteApi.addFavorite(id);
      }

      if (!mounted) return;

      setState(() {
        if (isFavorite) {
          favoriteIds.remove(id);
        } else {
          favoriteIds.add(id);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFavorite
                ? '${p.name} supprimé des favoris'
                : '${p.name} ajouté aux favoris',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      sliver: SliverGrid.builder(
        gridDelegate:
        const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          mainAxisExtent: 300,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
        ),
        itemCount: widget.list.length,
        itemBuilder: (context, i) {
          final p = widget.list[i];
          final isFavorite = favoriteIds.contains(p.id.toString());

          return Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailScreen(p),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        photo(
                          p.image,
                          width: double.infinity,
                          height: double.infinity,
                        ),

                        Positioned(
                          top: 8,
                          right: 8,
                          child: Material(
                            color: Colors.white.withOpacity(0.9),
                            shape: const CircleBorder(),
                            child: IconButton(
                              tooltip: 'Favoris',
                              onPressed: loadingFavorites
                                  ? null
                                  : () => toggleFavorite(p),
                              icon: Icon(
                                isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: isFavorite
                                    ? Colors.red
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${p.price.toStringAsFixed(0)} DH',
                                style: const TextStyle(
                                  color: Color(0xFF8A6A25),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton.filled(
                              tooltip: 'Ajouter au panier',
                              onPressed: () => addToCart(context, p),
                              icon: const Icon(
                                Icons.add,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class ProductsScreen extends StatefulWidget {
  final String initialCategory;

  const ProductsScreen({
    super.key,
    this.initialCategory = 'Tous',
  });

  @override
  State<ProductsScreen> createState() =>
      _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late String category = widget.initialCategory;

  String query = '';

  late Future<List<Product>> productsFuture;

  @override
  void initState() {
    super.initState();
    productsFuture = ProductApi.fetchProducts();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Erreur : ${snapshot.error}'),
          );
        }

        final products = snapshot.data ?? [];

        final list = products.where((p) =>
        (category == 'Tous' || p.category == category) &&
            p.name.toLowerCase().contains(query.toLowerCase())
        ).toList();

        final categories = <String>{
          for (final p in products) p.category,
        };

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList.list(
                children: [
                  TextField(
                    onChanged: (v) =>
                        setState(() => query = v),
                    decoration: const InputDecoration(
                      hintText: 'Rechercher un soin',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in ['Tous', ...categories])
                        ChoiceChip(
                          label: Text(c),
                          selected: c == category,
                          onSelected: (_) {
                            setState(() => category = c);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            ProductGrid(list),
          ],
        );
      },
    );
  }
}

class DetailScreen extends StatelessWidget {
  final Product product;

  const DetailScreen(this.product, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product.category),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: photo(
              product.image,
              width: double.infinity,
              height: 420,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            product.name,
            style: GoogleFonts.playfairDisplay(
              fontSize: 28,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${product.price.toStringAsFixed(0)} DH',
            style: const TextStyle(
              fontSize: 22,
              color: Color(0xFF8A6A25),
            ),
          ),
          const SizedBox(height: 12),
          Text(product.description),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () => addToCart(context, product),
            icon: const Icon(
              Icons.shopping_bag_outlined,
            ),
            label: const Text('Ajouter au panier'),
          ),
        ),
      ),
    );
  }
}

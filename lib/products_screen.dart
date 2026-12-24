import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'product.dart';

void addToCart(BuildContext context, Product p) {
  changeQty(p, 1);
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text('${p.name} ajouté au panier')));
}

class ProductGrid extends StatelessWidget {
  final List<Product> list;
  const ProductGrid(this.list, {super.key});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 240,
            mainAxisExtent: 300,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14),
        itemCount: list.length,
        itemBuilder: (context, i) {
          final p = list[i];
          return Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => DetailScreen(p))),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                        child: photo(p.image,
                            width: double.infinity, height: double.infinity)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            Row(children: [
                              Expanded(
                                child: Text(
                                    '${p.price.toStringAsFixed(0)} DH',
                                    style: const TextStyle(
                                        color: Color(0xFF8A6A25),
                                        fontWeight: FontWeight.bold)),
                              ),
                              IconButton.filled(
                                  tooltip: 'Ajouter au panier',
                                  onPressed: () => addToCart(context, p),
                                  icon: const Icon(Icons.add, size: 18)),
                            ]),
                          ]),
                    ),
                  ]),
            ),
          );
        },
      ),
    );
  }
}

class ProductsScreen extends StatefulWidget {
  final String initialCategory;
  const ProductsScreen({super.key, this.initialCategory = 'Tous'});
  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late String category = widget.initialCategory;
  String query = '';

  @override
  Widget build(BuildContext context) {
    final list = products
        .where((p) =>
    (category == 'Tous' || p.category == category) &&
        p.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return CustomScrollView(slivers: [
      SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverList.list(children: [
          TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: const InputDecoration(
                hintText: 'Rechercher un soin', prefixIcon: Icon(Icons.search)),
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in ['Tous', ...{for (final p in products) p.category}])
              ChoiceChip(
                  label: Text(c),
                  selected: c == category,
                  onSelected: (_) => setState(() => category = c)),
          ]),
        ]),
      ),
      ProductGrid(list),
    ]);
  }
}

class DetailScreen extends StatelessWidget {
  final Product product;
  const DetailScreen(this.product, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.category)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: photo(product.image, width: double.infinity, height: 420)),
        const SizedBox(height: 20),
        Text(product.name, style: GoogleFonts.playfairDisplay(fontSize: 28)),
        const SizedBox(height: 6),
        Text('${product.price.toStringAsFixed(0)} DH',
            style: const TextStyle(fontSize: 22, color: Color(0xFF8A6A25))),
        const SizedBox(height: 12),
        Text(product.description),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
              onPressed: () => addToCart(context, product),
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Ajouter au panier')),
        ),
      ),
    );
  }
}
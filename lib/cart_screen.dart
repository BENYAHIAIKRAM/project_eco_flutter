import 'package:flutter/material.dart';
import 'product.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: cart,
      builder: (context, items, _) {
        if (items.isEmpty) {
          return const Center(
              child: Text(
                  'Votre panier est vide.\nAjoutez un soin depuis la boutique.',
                  textAlign: TextAlign.center));
        }
        final total = items.entries
            .fold<double>(0, (sum, e) => sum + e.key.price * e.value);
        return Column(children: [
          Expanded(
            child: ListView(children: [
              for (final e in items.entries)
                ListTile(
                  leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: photo(e.key.image, width: 56, height: 56)),
                  title: Text(e.key.name),
                  subtitle: Text('${e.key.price.toStringAsFixed(0)} DH'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                        onPressed: () => changeQty(e.key, -1),
                        icon: const Icon(Icons.remove_circle_outline)),
                    Text('${e.value}'),
                    IconButton(
                        onPressed: () => changeQty(e.key, 1),
                        icon: const Icon(Icons.add_circle_outline)),
                  ]),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Les commandes arrivent bientôt'))),
                child: Text('Commander, ${total.toStringAsFixed(0)} DH'),
              ),
            ),
          ),
        ]);
      },
    );
  }
}
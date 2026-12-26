
import 'package:flutter/material.dart';

import 'cart_item.dart';
import 'product.dart';
import 'services/cart_api.dart';
import 'services/order_api.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late Future<List<CartItem>> cartFuture;
  bool isOrdering = false;

  @override
  void initState() {
    super.initState();
    cartFuture = CartApi.fetchCart();
  }

  void refreshCart() {
    setState(() {
      cartFuture = CartApi.fetchCart();
    });
  }

  Future<void> changeQuantity(CartItem item, int delta) async {
    try {
      final newQuantity = item.quantity + delta;

      if (newQuantity <= 0) {
        await CartApi.removeFromCart(item.productId);
      } else {
        await CartApi.updateQuantity(
          item.productId,
          newQuantity,
        );
      }

      refreshCart();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  Future<void> deleteItem(CartItem item) async {
    try {
      await CartApi.removeFromCart(item.productId);
      refreshCart();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  // Valider la commande
  Future<void> checkout() async {
    if (isOrdering) return;

    setState(() {
      isOrdering = true;
    });

    try {
      final result = await OrderApi.createOrder();

      if (!mounted) return;

      refreshCart();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Commande confirmée ! Total : '
                '${(result['total'] as num).toStringAsFixed(2)} DH',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isOrdering = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CartItem>>(
      future: cartFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Erreur : ${snapshot.error}'),
          );
        }

        final items = snapshot.data ?? [];

        if (items.isEmpty) {
          return const Center(
            child: Text(
              'Votre panier est vide.\n'
                  'Ajoutez un soin depuis la boutique.',
              textAlign: TextAlign.center,
            ),
          );
        }

        final total = items.fold<double>(
          0,
              (sum, item) => sum + item.price * item.quantity,
        );

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: photo(
                          item.image,
                          width: 56,
                          height: 56,
                        ),
                      ),
                      title: Text(item.name),
                      subtitle: Text(
                        '${item.price.toStringAsFixed(0)} DH',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () =>
                                changeQuantity(item, -1),
                            icon: const Icon(
                              Icons.remove_circle_outline,
                            ),
                          ),
                          Text('${item.quantity}'),
                          IconButton(
                            onPressed: () =>
                                changeQuantity(item, 1),
                            icon: const Icon(
                              Icons.add_circle_outline,
                            ),
                          ),
                          IconButton(
                            onPressed: () => deleteItem(item),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total :',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${total.toStringAsFixed(2)} DH',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: isOrdering ? null : checkout,
                      child: isOrdering
                          ? const CircularProgressIndicator()
                          : Text(
                        'Commander - '
                            '${total.toStringAsFixed(2)} DH',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

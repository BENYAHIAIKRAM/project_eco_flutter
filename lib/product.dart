import 'dart:convert';
import 'package:flutter/material.dart';

class Product {
  final String id;
  final String name;
  final String category;
  final String description;
  final String image;
  final double price;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.image,
    required this.price,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      price: (json['price'] as num).toDouble(),
    );
  }
}

// Panier en mémoire : produit -> quantité
final cart = ValueNotifier<Map<Product, int>>({});

void changeQty(Product p, int delta) {
  final next = Map<Product, int>.of(cart.value);
  final q = (next[p] ?? 0) + delta;
  q > 0 ? next[p] = q : next.remove(p);
  cart.value = next;
}

// Image choisie (data:), lien internet ou fichier dans assets
Widget photo(String name, {double? width, double? height}) {
  Widget missing(BuildContext context, Object error, StackTrace? stack) =>
      SizedBox(width: width, height: height, child: const Icon(Icons.spa));

  if (name.startsWith('data:')) {
    return Image.memory(base64Decode(name.split(',').last),
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: missing);
  }
  if (name.startsWith('http')) {
    return Image.network(name,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: missing);
  }
  return Image.asset('assets/images/$name.jpg',
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: missing);
}
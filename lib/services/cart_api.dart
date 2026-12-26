
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

import '../cart_item.dart';
import '../product.dart';

class CartApi {
  static const String baseUrl = 'http://localhost:8080';

  // Récupérer l'UID de l'utilisateur connecté
  static String get uid {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    return user.uid;
  }

  // Récupérer uniquement le panier de l'utilisateur connecté
  static Future<List<CartItem>> fetchCart() async {
    final response = await http.get(
      Uri.parse('$baseUrl/cart/$uid'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) {
        return CartItem.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();
    }

    throw Exception('Erreur lors du chargement du panier');
  }

  // Ajouter un produit au panier de l'utilisateur
  static Future<void> addToCart(Product product) async {
    final response = await http.post(
      Uri.parse('$baseUrl/cart'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'uid': uid,
        'productId': product.id,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Impossible d’ajouter le produit');
    }
  }

  // Modifier la quantité d'un produit
  static Future<void> updateQuantity(
      String productId,
      int quantity,
      ) async {
    final response = await http.put(
      Uri.parse(
        '$baseUrl/cart/$uid/${Uri.encodeComponent(productId)}',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'quantity': quantity,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Impossible de modifier la quantité');
    }
  }

  // Supprimer un produit du panier
  static Future<void> removeFromCart(String productId) async {
    final response = await http.delete(
      Uri.parse(
        '$baseUrl/cart/$uid/${Uri.encodeComponent(productId)}',
      ),
    );

    if (response.statusCode != 200) {
      throw Exception('Impossible de supprimer le produit');
    }
  }
}

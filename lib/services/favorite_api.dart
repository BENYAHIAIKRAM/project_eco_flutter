
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import '../product.dart';

class FavoriteApi {
  static const String baseUrl = 'http://localhost:8080';

  // Récupérer les favoris de l'utilisateur connecté
  static Future<List<Product>> fetchFavorites() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    final response = await http.get(
      Uri.parse('$baseUrl/favorites/${user.uid}'),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((item) => Product.fromJson(item)).toList();
    }

    throw Exception('Erreur lors du chargement des favoris');
  }

  // Ajouter un favori
  static Future<void> addFavorite(String productId) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    final response = await http.post(
      Uri.parse('$baseUrl/favorites'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'uid': user.uid,
        'productId': productId,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Erreur lors de l’ajout aux favoris');
    }
  }

  // Supprimer un favori
  static Future<void> removeFavorite(String productId) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/favorites/${user.uid}/$productId'),
    );

    if (response.statusCode != 200) {
      throw Exception('Erreur lors de la suppression du favori');
    }
  }
}

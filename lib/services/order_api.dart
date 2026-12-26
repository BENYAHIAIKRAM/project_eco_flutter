
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

class OrderApi {
  static const String baseUrl = 'http://localhost:8080';

  // Récupérer l'utilisateur connecté
  static String get uid {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    return user.uid;
  }

  // Valider une commande
  static Future<Map<String, dynamic>> createOrder() async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'uid': uid,
      }),
    );

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(
        jsonDecode(response.body),
      );
    }

    throw Exception(utf8.decode(response.bodyBytes));
  }

  // Récupérer uniquement les commandes de l'utilisateur connecté
  static Future<List<dynamic>> fetchOrders() async {
    final response = await http.get(
      Uri.parse('$baseUrl/orders/$uid'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception('Erreur lors du chargement des commandes');
  }
}

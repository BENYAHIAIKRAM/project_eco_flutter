
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

class OrderApi {
  static const String baseUrl = 'http://localhost:8080';

  static String get uid {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Utilisateur non connecté');
    }

    return user.uid;
  }

  static Future<Map<String, dynamic>> createOrder({
    required String customerName,
    required String phone,
    required String city,
    required String address,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'uid': uid,
        'customerName': customerName,
        'phone': phone,
        'city': city,
        'address': address,
        'paymentMethod': 'cash_on_delivery',
      }),
    );

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(
        jsonDecode(response.body),
      );
    }

    throw Exception(utf8.decode(response.bodyBytes));
  }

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

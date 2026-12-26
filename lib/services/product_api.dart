
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../product.dart';

class ProductApi {
  static const String baseUrl = 'http://localhost:8080';
  static Future<List<Product>> fetchProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/products'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) {
        return Product.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();
    }

    throw Exception('Erreur HTTP : ${response.statusCode}');
  }
}

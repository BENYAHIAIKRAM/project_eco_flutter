
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../category.dart';

class CategoryApi {
  static const String baseUrl = 'http://localhost:8080';

  static Future<List<Category>> fetchCategories() async {
    final response = await http.get(
      Uri.parse('$baseUrl/categories'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) {
        return Category.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();
    }

    throw Exception('Erreur HTTP : ${response.statusCode}');
  }
}

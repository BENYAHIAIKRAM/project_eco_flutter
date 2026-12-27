import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

const adminEmails = ['admin@skincare.com'];
bool isAdmin(String? email) => adminEmails.contains(email?.toLowerCase());

const baseUrl = 'http://localhost:8080';

Future<dynamic> send(String method, String path,
    [Map<String, dynamic>? body]) async {
  final request = http.Request(method, Uri.parse('$baseUrl$path'));
  if (method != 'GET') {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Content-Type'] = 'application/json';
  }
  if (body != null) request.body = jsonEncode(body);
  final response = await http.Response.fromStream(await request.send());
  if (response.statusCode >= 300) {
    throw Exception('Erreur ${response.statusCode}');
  }
  return method == 'GET' ? jsonDecode(response.body) : null;
}
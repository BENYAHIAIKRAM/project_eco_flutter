
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import 'product.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;

  static const String baseUrl = 'http://localhost:8080';

  Future<void> register(
      String name,
      String email,
      String password,
      ) async {
    // 1. Créer le compte dans Firebase
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // 2. Ajouter le nom dans Firebase
    await result.user!.updateDisplayName(name);

    // 3. Enregistrer l'utilisateur dans MongoDB
    final response = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'uid': result.user!.uid,
        'name': name,
        'email': email,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Erreur MongoDB : ${utf8.decode(response.bodyBytes)}',
      );
    }
  }

  Future<void> login(String email, String password) =>
      _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> logout() {
    cart.value = {};
    return _auth.signOut();
  }
}

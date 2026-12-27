import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'auth_service.dart';
import 'services/admin_api.dart';
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});
  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void message(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  Future<void> login() async {
    final mail = email.text.trim();
    if (!isAdmin(mail)) {
      message('Accès refusé : compte non administrateur');
      return;
    }
    try {
      await AuthService().login(mail, password.text);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } on FirebaseAuthException {
      if (mounted) message('Email ou mot de passe incorrect');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Administration')),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        const Icon(Icons.admin_panel_settings, size: 90),
        const SizedBox(height: 24),
        TextField(
            controller: email,
            decoration: const InputDecoration(labelText: 'Email admin')),
        const SizedBox(height: 12),
        TextField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Mot de passe')),
        const SizedBox(height: 20),
        FilledButton(onPressed: login, child: const Text('Se connecter')),
      ]),
    );
  }
}
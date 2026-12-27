import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'admin_login_screen.dart';
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool isRegister = false;
  bool loading = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> run(Future<void> Function() action) async {
    setState(() => loading = true);
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      const errors = {
        'invalid-credential': 'Email ou mot de passe incorrect',
        'email-already-in-use': 'Cet email est déjà utilisé',
        'weak-password': 'Mot de passe trop faible (6 caractères minimum)',
        'invalid-email': 'Email invalide',
      };
      message(errors[e.code] ?? 'Erreur : ${e.code}');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void submit() {
    final mail = email.text.trim();
    if (mail.isEmpty ||
        password.text.isEmpty ||
        (isRegister && name.text.trim().isEmpty)) {
      message('Remplissez tous les champs');
      return;
    }
    run(() => isRegister
        ? AuthService().register(name.text.trim(), mail, password.text)
        : AuthService().login(mail, password.text));
  }

  void reset() {
    if (email.text.trim().isEmpty) {
      message("Saisissez d'abord votre email");
      return;
    }
    run(() async {
      await AuthService().resetPassword(email.text.trim());
      message('Si un compte existe, un email a été envoyé');
    });
  }

  Widget field(TextEditingController c, String label, {bool hidden = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        obscureText: hidden,
        decoration: InputDecoration(
            labelText: label, border: const OutlineInputBorder()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Icon(Icons.spa, size: 80, color: Color(0xFFC76B7E)),
            Text(isRegister ? 'Créer un compte' : 'Connexion',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            if (isRegister) field(name, 'Nom'),
            field(email, 'Email'),
            field(password, 'Mot de passe', hidden: true),
            FilledButton(
              onPressed: loading ? null : submit,
              child: Text(isRegister ? "S'inscrire" : 'Se connecter'),
            ),
            if (!isRegister)
              TextButton(
                  onPressed: loading ? null : reset,
                  child: const Text('Mot de passe oublié ?')),
            TextButton(
              onPressed: () => setState(() => isRegister = !isRegister),
              child: Text(
                  isRegister ? "J'ai déjà un compte" : 'Créer un compte'),
            ),
            TextButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AdminLoginScreen())),
              child: const Text('Espace administrateur'),
            ),
          ]),
        ),
      ),
    );
  }
}
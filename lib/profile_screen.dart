import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final user = FirebaseAuth.instance.currentUser!;
  late final name = TextEditingController(text: user.displayName);

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save() async {
    String text = 'Profil mis à jour';
    try {
      await user.updateDisplayName(name.text.trim());
    } on FirebaseAuthException catch (e) {
      text = 'Erreur : ${e.code}';
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(24), children: [
      const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
      const SizedBox(height: 12),
      Text(user.email ?? '', textAlign: TextAlign.center),
      TextField(
          controller: name,
          decoration: const InputDecoration(labelText: 'Nom')),
      const SizedBox(height: 16),
      FilledButton(onPressed: save, child: const Text('Enregistrer')),
      OutlinedButton(
          onPressed: AuthService().logout,
          child: const Text('Se déconnecter')),
    ]);
  }
}
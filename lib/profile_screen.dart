
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final user = FirebaseAuth.instance.currentUser!;

  static const String baseUrl = 'http://localhost:8080';

  late final TextEditingController name;

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: user.displayName ?? '');
    loadProfile();
  }

  // Récupérer les informations depuis MongoDB
  Future<void> loadProfile() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/${user.uid}'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        name.text = data['name'] ?? '';
      } else if (response.statusCode != 404) {
        throw Exception('Impossible de récupérer le profil');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Enregistrer les modifications dans MongoDB et Firebase
  Future<void> save() async {
    final newName = name.text.trim();

    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez saisir votre nom')),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'uid': user.uid,
          'name': newName,
          'email': user.email,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur lors de la mise à jour MongoDB');
      }

      await user.updateDisplayName(newName);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil mis à jour avec succès !'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const CircleAvatar(
          radius: 40,
          child: Icon(Icons.person, size: 40),
        ),

        const SizedBox(height: 12),

        Text(
          user.email ?? '',
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 24),

        TextField(
          controller: name,
          decoration: const InputDecoration(
            labelText: 'Nom',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),

        const SizedBox(height: 20),

        FilledButton(
          onPressed: isSaving ? null : save,
          child: isSaving
              ? const CircularProgressIndicator()
              : const Text('Enregistrer'),
        ),

        const SizedBox(height: 10),

        OutlinedButton(
          onPressed: () => AuthService().logout(),
          child: const Text('Se déconnecter'),
        ),
      ],
    );
  }
}

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'admin_dashboard.dart';
import 'services/admin_api.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SkinCareApp());
}

class SkinCareApp extends StatelessWidget {
  const SkinCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF0F3D2E);
    const background = Color(0xFFF7F8F5);
    return MaterialApp(
      title: 'Skin Care',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: green,
            primary: green,
            secondary: const Color(0xFFB8934A),
            surface: background),
        scaffoldBackgroundColor: background,
        textTheme: Theme.of(context).textTheme,
        appBarTheme: const AppBarTheme(
            backgroundColor: background,
            foregroundColor: green,
            centerTitle: true,
            scrolledUnderElevation: 0),
        navigationBarTheme: const NavigationBarThemeData(
            backgroundColor: Colors.white, indicatorColor: Color(0xFFDDEBE1)),
        filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
                padding:
                const EdgeInsets.symmetric(horizontal: 28, vertical: 18))),
        inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none)),
        snackBarTheme:
        const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.userChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          final user = snapshot.data;
          if (user == null) return const LoginScreen();
          return isAdmin(user.email) ? const AdminDashboard() : const HomeScreen();
        },
      ),
    );
  }
}
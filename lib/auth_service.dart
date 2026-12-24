import 'package:firebase_auth/firebase_auth.dart';
import 'product.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;

  Future<void> register(String name, String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    await result.user!.updateDisplayName(name);
  }

  Future<void> login(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> logout() {
    cart.value = {};
    return _auth.signOut();
  }
}
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TestAuthPage extends StatefulWidget {
  const TestAuthPage({super.key});
  @override
  State<TestAuthPage> createState() => _TestAuthPageState();
}

class _TestAuthPageState extends State<TestAuthPage> {
  final FirebaseAuth auth = FirebaseAuth.instance;
  String msg = 'idle';

  Future<void> signup() async {
    try {
      final cred = await auth.createUserWithEmailAndPassword(
        email: 'client@test.com',
        password: '123456',
      );
      setState(() => msg = 'Created uid: ${cred.user?.uid}');
    } catch (e) {
      setState(() => msg = 'Error: $e');
    }
  }

  Future<void> signin() async {
    try {
      final cred = await auth.signInWithEmailAndPassword(
        email: 'client@test.com',
        password: '123456',
      );
      setState(() => msg = 'Signed in uid: ${cred.user?.uid}');
    } catch (e) {
      setState(() => msg = 'Error: $e');
    }
  }

  Future<void> signout() async {
    await auth.signOut();
    setState(() => msg = 'Signed out');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Test Auth Firebase')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(onPressed: signup, child: const Text('Créer user')),
          ElevatedButton(onPressed: signin, child: const Text('Se connecter')),
          ElevatedButton(onPressed: signout, child: const Text('Se déconnecter')),
          const SizedBox(height: 16),
          Text(msg),
        ],
      ),
    );
  }
}

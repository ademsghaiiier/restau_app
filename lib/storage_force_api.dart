import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ForceStorageApiPage extends StatefulWidget {
  const ForceStorageApiPage({super.key});

  @override
  State<ForceStorageApiPage> createState() => _ForceStorageApiPageState();
}

class _ForceStorageApiPageState extends State<ForceStorageApiPage> {
  String status = 'idle';

  Future<void> createBucketViaApi() async {
    setState(() => status = '⏳ Tentative de création du bucket...');

    try {
      const projectId = 'restaurant_app_groupe5'; // ton ID Firebase exact
      const url =
          'https://firebasestorage.googleapis.com/v0/b/$projectId.appspot.com/o/test.txt';

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'text/plain'},
        body: 'Hello Firebase Storage auto-create',
      );

      if (response.statusCode == 200) {
        setState(() => status = '✅ Bucket créé automatiquement et fichier uploadé.');
      } else {
        setState(() => status =
        '❌ Erreur HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      setState(() => status = '⚠️ Exception: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Création du bucket Storage via API')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: createBucketViaApi,
              child: const Text('Créer le bucket Storage'),
            ),
            const SizedBox(height: 16),
            Text(status),
          ],
        ),
      ),
    );
  }
}

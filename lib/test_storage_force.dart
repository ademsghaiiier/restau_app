import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';

class TestStorageForcePage extends StatefulWidget {
  const TestStorageForcePage({super.key});
  @override
  State<TestStorageForcePage> createState() => _TestStorageForcePageState();
}

class _TestStorageForcePageState extends State<TestStorageForcePage> {
  final FirebaseStorage storage = FirebaseStorage.instance;
  String status = 'idle';

  Future<void> forceCreateBucket() async {
    setState(() => status = 'uploading...');
    try {
      final data = Uint8List.fromList('hello bucket'.codeUnits);
      final ref = storage.ref().child('force_test/hello.txt');
      await ref.putData(data);
      final url = await ref.getDownloadURL();
      setState(() => status = '✅ Uploaded: $url');
    } catch (e) {
      setState(() => status = '❌ Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Force Storage Bucket')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: forceCreateBucket,
              child: const Text('Créer bucket Firebase Storage'),
            ),
            const SizedBox(height: 16),
            Text(status),
          ],
        ),
      ),
    );
  }
}

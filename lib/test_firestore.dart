import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class TestFirestorePage extends StatefulWidget {
  const TestFirestorePage({super.key});
  @override
  State<TestFirestorePage> createState() => _TestFirestorePageState();
}

class _TestFirestorePageState extends State<TestFirestorePage> {
  final FirebaseFirestore db = FirebaseFirestore.instance;
  String status = 'idle';

  Future<void> writeCategory() async {
    setState(() => status = 'writing...');
    final doc = await db.collection('categories').add({
      'name': 'Pizza',
      'imageUrl': '',
      'order': 1,
    });
    setState(() => status = 'wrote ${doc.id}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Test Firestore')),
      body: Column(
        children: [
          ElevatedButton(
            onPressed: writeCategory,
            child: const Text('Créer catégorie "Pizza"'),
          ),
          const SizedBox(height: 12),
          Text('Status: $status'),
          const SizedBox(height: 12),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: db.collection('categories').snapshots(),
              builder: (context, snap) {
                if (!snap.hasData) return const CircularProgressIndicator();
                final docs = snap.data!.docs;
                return ListView(
                  children: docs.map((d) => ListTile(
                    title: Text(d['name'] ?? 'no-name'),
                    subtitle: Text(d.id),
                  )).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

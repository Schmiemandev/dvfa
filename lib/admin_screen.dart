import 'package:flutter/material.dart';
import 'api_client.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late final Future<List<dynamic>> _customers = ApiClient.instance.getCustomers();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bank Admin'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _customers,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                '${snapshot.error}',
                style: const TextStyle(fontSize: 16, color: Color(0xFF778DA9)),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              for (final c in snapshot.data!.cast<Map<String, dynamic>>())
                Card(
                  color: const Color(0xFF1B263B),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      c['name'] as String,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      '${c['account_id']} · ${c['role']} · PIN ${c['pin']}',
                      style: const TextStyle(color: Color(0xFF778DA9)),
                    ),
                    trailing: Text(
                      c['balance'] as String,
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

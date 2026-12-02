import 'package:flutter/material.dart';
import 'api_client.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<Map<String, dynamic>> _history;

  @override
  void initState() {
    super.initState();
    _history = _load();
  }

  Future<Map<String, dynamic>> _load() async {
    await ApiClient.instance.ensureSession();
    return ApiClient.instance.getTransactions(ApiClient.instance.accountId!);
  }

  void _retry() {
    setState(() => _history = _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account History'),
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _history,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _Offline(onRetry: _retry);
          }

          final data = snapshot.data!;
          final transactions = data['transactions'] as List<dynamic>;
          return ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              Text(
                data['name'] as String,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE0E1DD),
                ),
              ),
              Text(
                'Account ${data['account_id']} · ${data['balance']}',
                style: const TextStyle(fontSize: 14, color: Color(0xFF778DA9)),
              ),
              const SizedBox(height: 24),
              for (final tx in transactions.cast<Map<String, dynamic>>())
                Card(
                  color: const Color(0xFF1B263B),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(
                      tx['description'] as String,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      tx['date'] as String,
                      style: const TextStyle(color: Color(0xFF778DA9)),
                    ),
                    trailing: Text(
                      tx['amount'] as String,
                      style: TextStyle(
                        color: (tx['amount'] as String).startsWith('+')
                            ? Colors.greenAccent
                            : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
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

class _Offline extends StatelessWidget {
  final VoidCallback onRetry;

  const _Offline({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: Color(0xFF778DA9)),
            const SizedBox(height: 16),
            const Text(
              'Can\'t reach the server. Start the mock backend and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Color(0xFF778DA9)),
            ),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

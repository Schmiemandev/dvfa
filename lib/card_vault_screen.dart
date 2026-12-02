import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

class CardVaultScreen extends StatefulWidget {
  const CardVaultScreen({super.key});

  @override
  State<CardVaultScreen> createState() => _CardVaultScreenState();
}

class _CardVaultScreenState extends State<CardVaultScreen> {
  final LocalAuthentication _auth = LocalAuthentication();
  bool _unlocked = false;

  Future<void> _unlockWithBiometrics() async {
    try {
      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: 'Authenticate to reveal your card details',
        biometricOnly: true,
      );

      if (didAuthenticate) {
        setState(() => _unlocked = true);
      } else {
        _showError('Biometric authentication failed.');
      }
    } on LocalAuthException catch (e) {
      _showError('Biometric authentication unavailable (${e.code.name}).');
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Card Vault'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF415A77), Color(0xFF1B263B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DVFA Platinum Debit',
                        style: TextStyle(color: Color(0xFFE0E1DD), fontSize: 16),
                      ),
                      Icon(Icons.contactless, color: Color(0xFFE0E1DD)),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    _unlocked ? '4929 7105 3384 4821' : '•••• •••• •••• 4821',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontFamily: 'monospace',
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _CardField(label: 'EXPIRES', value: _unlocked ? '09/29' : '••/••'),
                      const SizedBox(width: 32),
                      _CardField(label: 'CVV', value: _unlocked ? '317' : '•••'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            if (!_unlocked)
              ElevatedButton.icon(
                onPressed: _unlockWithBiometrics,
                icon: const Icon(Icons.fingerprint),
                label: const Text(
                  'REVEAL CARD DETAILS',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF778DA9),
                  foregroundColor: const Color(0xFF0D1B2A),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              )
            else
              const Text(
                'Card details unlocked.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.greenAccent, fontSize: 16),
              ),
          ],
        ),
      ),
    );
  }
}

class _CardField extends StatelessWidget {
  final String label;
  final String value;

  const _CardField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF778DA9), fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CryptoWalletScreen extends StatefulWidget {
  const CryptoWalletScreen({super.key});

  @override
  State<CryptoWalletScreen> createState() => _CryptoWalletScreenState();
}

class _CryptoWalletScreenState extends State<CryptoWalletScreen> {
  static const MethodChannel _securityChannel =
      MethodChannel('com.schmiemandev.dvfa/security');

  static const List<String> _recoveryPhrase = [
    'orbit', 'velvet', 'canyon', 'harbor',
    'lumber', 'pistol', 'frost', 'ember',
    'galaxy', 'ritual', 'meadow', 'anchor',
  ];

  bool? _isCompromised;

  @override
  void initState() {
    super.initState();
    _runSecurityCheck();
  }

  Future<void> _runSecurityCheck() async {
    bool compromised;
    try {
      compromised =
          await _securityChannel.invokeMethod<bool>('isDeviceCompromised') ?? false;
    } on MissingPluginException {
      compromised = false;
    } on PlatformException {
      compromised = false;
    }
    if (mounted) {
      setState(() => _isCompromised = compromised);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crypto Wallet'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: switch (_isCompromised) {
          null => const Center(child: CircularProgressIndicator()),
          true => const _SecurityViolation(),
          false => const _WalletDetails(phrase: _recoveryPhrase),
        },
      ),
    );
  }
}

class _SecurityViolation extends StatelessWidget {
  const _SecurityViolation();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.gpp_bad, size: 80, color: Colors.redAccent),
        SizedBox(height: 24),
        Text(
          'Security Policy Violation',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFFE0E1DD),
          ),
        ),
        SizedBox(height: 12),
        Text(
          'To protect your assets, the Crypto Wallet can\'t be used on rooted '
          'or jailbroken devices, emulators, or with USB debugging turned on.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Color(0xFF778DA9)),
        ),
      ],
    );
  }
}

class _WalletDetails extends StatelessWidget {
  final List<String> phrase;

  const _WalletDetails({required this.phrase});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Wallet Balance',
          style: TextStyle(fontSize: 16, color: Color(0xFF778DA9)),
        ),
        const Text(
          '0.8421 BTC',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Color(0xFFE0E1DD),
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'Recovery Phrase',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFFE0E1DD),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          color: const Color(0xFF1B263B),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < phrase.length; i++)
                  Chip(
                    backgroundColor: const Color(0xFF0D1B2A),
                    label: Text(
                      '${i + 1}. ${phrase[i]}',
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

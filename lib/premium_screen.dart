import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PremiumLicense {
  // Never inlined, so the check stays a separate function in the compiled code.
  @pragma('vm:never-inline')
  static bool verify(String accountId, String code) {
    final parts = code.trim().toUpperCase().split('-');
    if (parts.length != 3 || parts[0] != 'PRM') return false;
    if (parts[1].length != 4 || parts[2].length != 4) return false;

    final value = int.tryParse(parts[1] + parts[2], radix: 16);
    if (value == null) return false;
    return value == _expectedValue(accountId);
  }

  @pragma('vm:never-inline')
  static int _expectedValue(String accountId) {
    var hash = 0x811C9DC5;
    for (final unit in accountId.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash ^ 0x2026D7FA;
  }
}

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  final TextEditingController _codeController = TextEditingController();
  String _accountId = '';
  bool _activated = false;

  @override
  void initState() {
    super.initState();
    _loadAccount();
  }

  Future<void> _loadAccount() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _accountId = prefs.getString('account_id') ?? '');
  }

  void _activate() {
    if (PremiumLicense.verify(_accountId, _codeController.text)) {
      setState(() => _activated = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid activation code.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DVFA Premium'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: _activated ? const _PremiumActive() : _activationForm(),
      ),
    );
  }

  Widget _activationForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.workspace_premium, size: 80, color: Color(0xFFE0E1DD)),
        const SizedBox(height: 24),
        const Text(
          'Unlock zero-fee transfers, higher limits and priority support. '
          'Enter the activation code from your Premium welcome letter.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Color(0xFF778DA9)),
        ),
        const SizedBox(height: 8),
        Text(
          'Account $_accountId',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: Color(0xFF778DA9)),
        ),
        const SizedBox(height: 32),
        TextField(
          controller: _codeController,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: 'Activation code',
            hintText: 'PRM-XXXX-XXXX',
            prefixIcon: const Icon(Icons.key),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _activate,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF778DA9),
            foregroundColor: const Color(0xFF0D1B2A),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text(
            'ACTIVATE',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

class _PremiumActive extends StatelessWidget {
  const _PremiumActive();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.verified, size: 80, color: Colors.greenAccent),
        SizedBox(height: 24),
        Text(
          'Premium activated',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFFE0E1DD),
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Zero-fee transfers and your higher limits are now active.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Color(0xFF778DA9)),
        ),
      ],
    );
  }
}

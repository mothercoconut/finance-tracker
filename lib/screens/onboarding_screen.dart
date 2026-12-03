import 'package:flutter/material.dart';

import '../database/settings_dao.dart';
import 'home_screen.dart';

/// First-run setup for the balance the user already has and their expected
/// monthly income. These values are stored locally and are not transactions.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.settingsDao});

  final SettingsDao? settingsDao;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _startingBalanceController = TextEditingController(text: '0');
  final _monthlyIncomeController = TextEditingController(text: '0');
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _startingBalanceController.dispose();
    _monthlyIncomeController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value, {bool allowNegative = false}) {
    final amount = double.tryParse(value?.trim() ?? '');
    if (amount == null || !amount.isFinite) return 'Enter a valid amount';
    if (!allowNegative && amount < 0) return 'Amount cannot be negative';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await (widget.settingsDao ?? SettingsDao()).completeOnboarding(
        startingBalance: double.parse(_startingBalanceController.text.trim()),
        monthlyIncome:
            double.tryParse(_monthlyIncomeController.text.trim()) ?? 0,
      );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Your setup could not be saved. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set up your finances')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(24),
              shrinkWrap: true,
              children: [
                const Icon(Icons.account_balance_wallet_outlined, size: 52),
                const SizedBox(height: 20),
                Text(
                  'Start with your current numbers',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'These are starting values only. Add income and expenses as '
                  'transactions so your balance can track what changes.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _startingBalanceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Starting balance',
                          prefixText: r'$ ',
                          helperText: 'Your balance before using this app',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => _validateAmount(
                          value,
                          allowNegative: true,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        controller: _monthlyIncomeController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Expected monthly income',
                          prefixText: r'$ ',
                          helperText: 'Optional planning figure; not added as income',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => (value?.trim().isEmpty ?? true)
                            ? null
                            : _validateAmount(value),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          style: TextStyle(color: Theme.of(context).colorScheme.error),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _saving ? null : _save,
                          icon: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.check),
                          label: Text(_saving ? 'Saving…' : 'Save and continue'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

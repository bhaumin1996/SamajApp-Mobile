import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/gujarati_text_field.dart';

class LoanScreen extends ConsumerStatefulWidget {
  const LoanScreen({super.key});

  @override
  ConsumerState<LoanScreen> createState() => _LoanScreenState();
}

class _LoanScreenState extends ConsumerState<LoanScreen> {
  final _amountController = TextEditingController();
  final _termController = TextEditingController(text: '12');
  final _purposeController = TextEditingController();
  final _guarantorNameController = TextEditingController();
  bool _submitting = false;
  String? _statusMessage;

  Future<void> _apply() async {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    final term = int.tryParse(_termController.text.trim()) ?? 12;
    if (amount <= 0 || _guarantorNameController.text.trim().isEmpty) return;

    setState(() {
      _submitting = true;
      _statusMessage = null;
    });

    try {
      final resp = await ref.read(apiClientProvider).dio.post(
        '/api/loans/apply',
        data: {
          'amountInr': amount,
          'termMonths': term,
          'interestRatePercent': 0,
          'purpose': _purposeController.text.trim(),
          'guarantors': [
            {
              'memberId': '00000000-0000-0000-0000-000000000000',
              'name': _guarantorNameController.text.trim(),
            }
          ],
        },
      );
      if (mounted) {
        setState(() {
          _statusMessage =
              'લોન અરજી સબમિટ થઈ ગઈ છે (Status: ${(resp.data as Map)['status']})';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _statusMessage = 'ભૂલ અથવા મોડ્યુલ બંધ છે: $e');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _termController.dispose();
    _purposeController.dispose();
    _guarantorNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('સમાજ લોન (Samaj Loan)')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'લોનની રકમ (₹)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _termController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'મુદત (મહિના)'),
            ),
            const SizedBox(height: 12),
            GujaratiTextField(
              controller: _purposeController,
              labelText: 'હેતુ (Purpose)',
            ),
            const SizedBox(height: 12),
            GujaratiTextField(
              controller: _guarantorNameController,
              labelText: 'જામીનદારનું નામ (Guarantor)',
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitting ? null : _apply,
              child: _submitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('અરજી સબમિટ કરો'),
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _statusMessage!,
                style: const TextStyle(
                  color: AppColors.maroon,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

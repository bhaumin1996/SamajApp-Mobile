import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/language/label_provider.dart';
import '../../../core/theme/app_theme.dart';

class DonationScreen extends ConsumerStatefulWidget {
  const DonationScreen({super.key});

  @override
  ConsumerState<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends ConsumerState<DonationScreen> {
  final _amountController = TextEditingController(text: '501');
  List<Map<String, dynamic>> _funds = [];
  String? _selectedFundId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFunds();
  }

  Future<void> _loadFunds() async {
    try {
      final resp =
          await ref.read(apiClientProvider).dio.get('/api/payments/funds');
      if (mounted) {
        final list = List<Map<String, dynamic>>.from(resp.data as List);
        setState(() {
          _funds = list;
          if (list.isNotEmpty) _selectedFundId = list.first['id'] as String;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _donate() async {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (amount <= 0 || _selectedFundId == null) return;

    final resp = await ref.read(apiClientProvider).dio.post(
      '/api/payments/order',
      data: {
        'fundId': _selectedFundId,
        'amountInr': amount,
      },
    );

    final orderId = (resp.data as Map<String, dynamic>)['razorpayOrderId'];

    // Section 1 (#4): On iOS, donations open in Safari outside the app.
    if (!kIsWeb && Platform.isIOS) {
      final uri = Uri.parse('https://localhost:7142/donate?orderId=$orderId');
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Razorpay Order Created: $orderId')),
      );
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(title: Text(lang.t('donation'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    value: _selectedFundId,
                    decoration: const InputDecoration(labelText: 'ફંડ પસંદ કરો'),
                    items: _funds
                        .map((f) => DropdownMenuItem(
                              value: f['id'] as String,
                              child: Text('${f['nameGu']} (${f['nameEn']})'),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedFundId = v),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'રકમ (₹)',
                      prefixText: '₹ ',
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepRed,
                    ),
                    onPressed: _donate,
                    child: Text(lang.t('donation')),
                  ),
                ],
              ),
            ),
    );
  }
}

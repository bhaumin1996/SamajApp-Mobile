import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/language/label_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/gujarati_text_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final String headerText;
  final String developedByCredit;
  final void Function(String identifier)? onSendOtp;

  const LoginScreen({
    super.key,
    this.headerText = '52/22 Kadva Patel',
    this.developedByCredit =
        'Developed by Bhaumin VijayKumar Patel\nKelisana, Vijapur · 9624166606',
    this.onSendOtp,
  });

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _identifierController = TextEditingController();

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final notifier = ref.read(languageProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.headerText),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Respectful Mataji / Samaj logo frame (never cropped, stretched, or behind buttons)
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: AppColors.samajRed,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.gold, width: 2),
                ),
                alignment: Alignment.center,
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.temple_hindu, size: 64, color: Colors.white),
                    SizedBox(height: 8),
                    Text(
                      'શ્રી બાવન બાવીસ કડવા પાટીદાર સમાજ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              GujaratiTextField(
                controller: _identifierController,
                labelText: lang.t('mobile_number'),
                fieldType: TransliterationFieldType.numeric,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  widget.onSendOtp?.call(_identifierController.text.trim());
                },
                child: Text(lang.t('send_otp')),
              ),
              const SizedBox(height: 20),
              // Language switcher: ગુજરાતી | हिंदी | English
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => notifier.switchLanguage('gu'),
                    child: const Text('ગુજરાતી'),
                  ),
                  const Text(' | '),
                  TextButton(
                    onPressed: () => notifier.switchLanguage('hi'),
                    child: const Text('हिंदी'),
                  ),
                  const Text(' | '),
                  TextButton(
                    onPressed: () => notifier.switchLanguage('en'),
                    child: const Text('English'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                widget.developedByCredit,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

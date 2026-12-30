import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/language/label_provider.dart';
import '../../../core/theme/app_theme.dart';

class ConsentScreen extends ConsumerStatefulWidget {
  const ConsentScreen({super.key});

  @override
  ConsumerState<ConsentScreen> createState() => _ConsentScreenState();
}

class _ConsentScreenState extends ConsumerState<ConsentScreen> {
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('ગોપનીયતા અને સંમતિ')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.gold),
                ),
                child: const SingleChildScrollView(
                  child: Text(
                    '52/22 કડવા પાટીદાર સમાજ એપ — ગોપનીયતા નીતિ (DPDP Act):\n\n'
                    '1. તમારું નામ, ગામ, શહેર અને સંપર્ક વિગતો માત્ર સમાજના સભ્યપદ અને મંજૂરી માટે ઉપયોગમાં લેવાશે.\n'
                    '2. મોબાઇલ નંબર અને સરનામું એનક્રિપ્ટેડ સ્વરૂપમાં સુરક્ષિત રાખવામાં આવે છે.\n'
                    '3. તમે ગમે ત્યારે એપમાંથી એકાઉન્ટ ડિલીટ કરવાની વિનંતી કરી શકો છો.\n'
                    '4. સમાજ એડમિન દ્વારા ચકાસણી પછી જ ડિરેક્ટરીમાં પ્રવેશ મળશે.',
                    style: TextStyle(fontSize: 16, height: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _accepted,
              onChanged: (v) => setState(() => _accepted = v ?? false),
              title: const Text('હું ગોપનીયતા નીતિ સાથે સંમત છું'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: !_accepted
                  ? null
                  : () async {
                      await ref
                          .read(authProvider.notifier)
                          .acceptConsent(lang.languageCode);
                      if (context.mounted) {
                        context.go('/register');
                      }
                    },
              child: const Text('આગળ વધો'),
            ),
          ],
        ),
      ),
    );
  }
}

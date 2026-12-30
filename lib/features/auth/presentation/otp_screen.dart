import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/language/label_provider.dart';
import '../../../core/theme/app_theme.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String identifier;
  final String? devOtpPreview;

  const OtpScreen({
    super.key,
    required this.identifier,
    this.devOtpPreview,
  });

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _otpController = TextEditingController();
  int _secondsLeft = 300;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = 300;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 0) {
        t.cancel();
      } else if (mounted) {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final auth = ref.watch(authProvider);

    final mins = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(title: Text(lang.t('verify_otp'))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'OTP ${widget.identifier} પર મોકલવામાં આવ્યો છે',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (widget.devOtpPreview != null) ...[
              const SizedBox(height: 8),
              Text(
                'Dev OTP: ${widget.devOtpPreview}',
                style: const TextStyle(
                  color: AppColors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: '6-digit OTP',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'સમય બાકી: $mins:$secs',
              style: const TextStyle(color: AppColors.textMuted),
            ),
            if (auth.errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                auth.errorMessage!,
                style: const TextStyle(color: AppColors.samajRed),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: auth.isLoading
                  ? null
                  : () async {
                      final ok = await ref
                          .read(authProvider.notifier)
                          .verifyOtp(widget.identifier, _otpController.text.trim());
                      if (ok && context.mounted) {
                        final state = ref.read(authProvider);
                        if (state.isApproved) {
                          context.go('/home');
                        } else {
                          context.go('/consent');
                        }
                      }
                    },
              child: auth.isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(lang.t('verify_otp')),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _secondsLeft > 240
                  ? null
                  : () async {
                      await ref
                          .read(authProvider.notifier)
                          .sendOtp(widget.identifier);
                      _startTimer();
                    },
              child: const Text('ફરીથી OTP મોકલો'),
            ),
          ],
        ),
      ),
    );
  }
}

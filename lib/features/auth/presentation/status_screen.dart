import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

class StatusScreen extends ConsumerWidget {
  const StatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    final (title, message, color, icon) = switch (auth.status) {
      MemberStatus.approved => (
          'મંજૂર (Approved)',
          'તમારું સભ્યપદ મંજૂર થઈ ગયું છે.',
          AppColors.green,
          Icons.check_circle,
        ),
      MemberStatus.rejected => (
          'નામંજૂર (Rejected)',
          'કારણ: ${auth.statusReason ?? "કોઈ કારણ આપવામાં આવ્યું નથી"}',
          AppColors.samajRed,
          Icons.cancel,
        ),
      MemberStatus.correctionRequested => (
          'સુધારો જરૂરી છે',
          'એડમિન નોંધ: ${auth.statusReason ?? "વિગતો ચકાસો"}',
          AppColors.maroon,
          Icons.edit_note,
        ),
      MemberStatus.blocked => (
          'બ્લોક (Blocked)',
          'તમારું એકાઉન્ટ બ્લોક કરવામાં આવ્યું છે. ${auth.statusReason ?? ""}',
          AppColors.samajRed,
          Icons.block,
        ),
      _ => (
          'મંજૂરી બાકી (Pending)',
          'તમારી નોંધણી શહેર એડમિન પાસે ચકાસણી હેઠળ છે.',
          AppColors.maroon,
          Icons.hourglass_top,
        ),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('એકાઉન્ટ સ્થિતિ')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(icon, size: 72, color: color),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: color),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 28),
            if (auth.status == MemberStatus.approved)
              ElevatedButton(
                onPressed: () => context.go('/home'),
                child: const Text('હોમ પર જાઓ'),
              ),
            if (auth.status == MemberStatus.correctionRequested)
              ElevatedButton(
                onPressed: () => context.go('/register'),
                child: const Text('વિગતો સુધારો'),
              ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () async {
                await ref.read(authProvider.notifier).logoutAll();
                if (context.mounted) context.go('/login');
              },
              child: const Text('લોગઆઉટ'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () async {
                await ref
                    .read(authProvider.notifier)
                    .requestAccountDeletion('User requested deletion');
                if (context.mounted) context.go('/login');
              },
              child: const Text(
                'એકાઉન્ટ ડિલીટ કરવાની વિનંતી કરો',
                style: TextStyle(color: AppColors.samajRed),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/language/label_provider.dart';
import '../../../core/theme/app_theme.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('52/22 Kadva Patel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 120,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.maroon,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.gold),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'સમાજ સ્નેહ મિલન',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'શ્રી બાવન બાવીસ કડવા પાટીદાર સમાજ',
                    style: TextStyle(color: AppColors.gold, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _QuickTile(
                    icon: Icons.people,
                    label: lang.t('members'),
                    onTap: () => context.push('/directory')),
                _QuickTile(
                    icon: Icons.event,
                    label: lang.t('events'),
                    onTap: () => context.push('/events')),
                _QuickTile(
                    icon: Icons.volunteer_activism,
                    label: lang.t('donation'),
                    onTap: () => context.push('/donate')),
                _QuickTile(
                    icon: Icons.favorite,
                    label: lang.t('matrimonial'),
                    onTap: () => context.push('/matrimony')),
                _QuickTile(
                    icon: Icons.business,
                    label: lang.t('business'),
                    onTap: () => context.push('/business')),
                _QuickTile(
                    icon: Icons.work,
                    label: lang.t('jobs'),
                    onTap: () => context.push('/jobs')),
              ],
            ),
            if (auth.isAdmin) ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => context.push('/admin/approvals'),
                icon: const Icon(Icons.admin_panel_settings),
                label: Text(lang.t('admin')),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.deepRed,
        unselectedItemColor: AppColors.textMuted,
        onTap: (i) {
          setState(() => _selectedIndex = i);
          if (i == 1) context.push('/directory');
          if (i == 2) context.push('/events');
          if (i == 3) context.push('/donate');
        },
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.home), label: lang.t('home')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.people), label: lang.t('members')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.event), label: lang.t('events')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.volunteer_activism),
              label: lang.t('donation')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.person), label: lang.t('profile')),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _QuickTile({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.gold),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.deepRed, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

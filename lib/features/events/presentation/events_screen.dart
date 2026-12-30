import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/language/label_provider.dart';
import '../../../core/theme/app_theme.dart';

class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  List<Map<String, dynamic>> _events = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final resp = await ref.read(apiClientProvider).dio.get('/api/events');
      if (mounted) {
        setState(() {
          _events = List<Map<String, dynamic>>.from(resp.data as List);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _register(String eventId) async {
    await ref.read(apiClientProvider).dio.post(
      '/api/events/$eventId/register',
      data: {'familyHeadCount': 1},
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('કાર્યક્રમ માટે નોંધણી થઈ ગઈ છે')),
      );
    }
  }

  void _shareOnWhatsApp(Map<String, dynamic> ev) {
    final msg = '52/22 કડવા પાટીદાર સમાજ\n'
        'કાર્યક્રમ: ${ev['titleGu']}\n'
        'સ્થળ: ${ev['venue']}\n'
        'સમય: ${ev['eventDate']}';
    Share.share(msg);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(title: Text(lang.t('events'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _events.isEmpty
              ? const Center(child: Text('હાલમાં કોઈ કાર્યક્રમ નથી'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _events.length,
                  itemBuilder: (ctx, i) {
                    final ev = _events[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.gold),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              ev['titleGu'] as String? ?? '',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text('સ્થળ: ${ev['venue']}'),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => _register(ev['id'] as String),
                              child: const Text('નોંધણી કરો'),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: () => _shareOnWhatsApp(ev),
                              icon: const Icon(Icons.share),
                              label: const Text('WhatsApp પર શેર કરો'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

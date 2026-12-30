import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

class NotificationsInboxScreen extends ConsumerStatefulWidget {
  const NotificationsInboxScreen({super.key});

  @override
  ConsumerState<NotificationsInboxScreen> createState() =>
      _NotificationsInboxScreenState();
}

class _NotificationsInboxScreenState
    extends ConsumerState<NotificationsInboxScreen> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final resp =
          await ref.read(apiClientProvider).dio.get('/api/notifications');
      if (mounted) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(resp.data as List);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markRead(String id) async {
    await ref.read(apiClientProvider).dio.post('/api/notifications/$id/read');
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('સૂચનાઓ (Inbox)')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? const Center(child: Text('કોઈ નવી સૂચના નથી'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _items.length,
                  itemBuilder: (ctx, i) {
                    final item = _items[i];
                    final isRead = item['isRead'] as bool? ?? false;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      color: isRead ? Colors.white : AppColors.cream,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: AppColors.gold),
                      ),
                      child: ListTile(
                        leading: Icon(
                          isRead
                              ? Icons.mark_email_read
                              : Icons.notifications_active,
                          color: isRead ? AppColors.textMuted : AppColors.deepRed,
                        ),
                        title: Text(item['title'] as String? ?? ''),
                        subtitle: Text(item['body'] as String? ?? ''),
                        onTap: isRead
                            ? null
                            : () => _markRead(item['id'] as String),
                      ),
                    );
                  },
                ),
    );
  }
}

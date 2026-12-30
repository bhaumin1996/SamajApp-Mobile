import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/language/label_provider.dart';
import '../../../core/theme/app_theme.dart';

class ApprovalListScreen extends ConsumerStatefulWidget {
  const ApprovalListScreen({super.key});

  @override
  ConsumerState<ApprovalListScreen> createState() => _ApprovalListScreenState();
}

class _ApprovalListScreenState extends ConsumerState<ApprovalListScreen> {
  List<Map<String, dynamic>> _pending = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final resp = await ref.read(apiClientProvider).dio.get('/api/approvals/pending');
      if (mounted) {
        setState(() {
          _pending = List<Map<String, dynamic>>.from(resp.data as List);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _decide(String approvalId, int decision, {String? reason}) async {
    await ref.read(apiClientProvider).dio.post(
      '/api/approvals/$approvalId/decide',
      data: {'decision': decision, 'reason': reason},
    );
    await _load();
  }

  Future<void> _promptReject(String approvalId) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('નામંજૂર કરવાનું કારણ'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(hintText: 'કારણ લખો (ફરજિયાત)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('રદ કરો'),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.trim().isNotEmpty) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('સબમિટ'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _decide(approvalId, 2, reason: reasonController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(title: Text('${lang.t('admin')} · ${lang.t('pending')}')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _pending.isEmpty
              ? const Center(child: Text('કોઈ મંજૂરી બાકી નથી'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _pending.length,
                  itemBuilder: (ctx, i) {
                    final item = _pending[i];
                    final id = item['approvalRequestId'] as String;
                    final dup = item['duplicateWarning'] as String?;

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
                              '${item['nameGu']} (${item['nameEn']})',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text('${item['villageName']} · ${item['mobileMasked']}'),
                            if (dup != null && dup.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.haloYellow.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'ચેતવણી: $dup',
                                  style: const TextStyle(color: AppColors.maroon),
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.green),
                              onPressed: () => _decide(id, 1, reason: 'Approved'),
                              child: Text(lang.t('approve')),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: () => _promptReject(id),
                              child: Text(lang.t('reject')),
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/language/label_provider.dart';
import '../../../core/theme/app_theme.dart';

class MatrimonyScreen extends ConsumerStatefulWidget {
  const MatrimonyScreen({super.key});

  @override
  ConsumerState<MatrimonyScreen> createState() => _MatrimonyScreenState();
}

class _MatrimonyScreenState extends ConsumerState<MatrimonyScreen> {
  List<Map<String, dynamic>> _profiles = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final resp = await ref.read(apiClientProvider).dio.get('/api/matrimony/profiles');
      if (mounted) {
        setState(() {
          _profiles = List<Map<String, dynamic>>.from(resp.data as List);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendInterest(String id) async {
    await ref.read(apiClientProvider).dio.post('/api/matrimony/profiles/$id/interest');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('રસની વિનંતી મોકલવામાં આવી છે')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(title: Text(lang.t('matrimonial'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _profiles.isEmpty
              ? const Center(child: Text('કોઈ પ્રોફાઇલ ઉપલબ્ધ નથી'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _profiles.length,
                  itemBuilder: (ctx, i) {
                    final p = _profiles[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AppColors.gold),
                      ),
                      child: ListTile(
                        title: Text('${p['fullName']} (${p['gender']})'),
                        subtitle: Text('${p['education']} · ${p['profession']}'),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(100, 40),
                          ),
                          onPressed: () => _sendInterest(p['id'] as String),
                          child: const Text('રસ મોકલો'),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

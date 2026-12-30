import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

class BusinessJobsScreen extends ConsumerStatefulWidget {
  final bool showJobsFirst;
  const BusinessJobsScreen({super.key, this.showJobsFirst = false});

  @override
  ConsumerState<BusinessJobsScreen> createState() => _BusinessJobsScreenState();
}

class _BusinessJobsScreenState extends ConsumerState<BusinessJobsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _businesses = [];
  List<Map<String, dynamic>> _jobs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.showJobsFirst ? 1 : 0,
    );
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final dio = ref.read(apiClientProvider).dio;
      final bizResp = await dio.get('/api/business-jobs/businesses');
      final jobResp = await dio.get('/api/business-jobs/jobs');
      if (mounted) {
        setState(() {
          _businesses = List<Map<String, dynamic>>.from(bizResp.data as List);
          _jobs = List<Map<String, dynamic>>.from(jobResp.data as List);
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('વ્યવસાય અને નોકરી'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: AppColors.gold,
          tabs: const [
            Tab(text: 'વ્યવસાય'),
            Tab(text: 'નોકરી'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _businesses.isEmpty
                    ? const Center(child: Text('કોઈ વ્યવસાય ઉપલબ્ધ નથી'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _businesses.length,
                        itemBuilder: (ctx, i) {
                          final b = _businesses[i];
                          return Card(
                            child: ListTile(
                              title: Text(b['name'] as String? ?? ''),
                              subtitle: Text('${b['category']} · ${b['location']}'),
                            ),
                          );
                        },
                      ),
                _jobs.isEmpty
                    ? const Center(child: Text('કોઈ નોકરી ઉપલબ્ધ નથી'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _jobs.length,
                        itemBuilder: (ctx, i) {
                          final j = _jobs[i];
                          return Card(
                            child: ListTile(
                              title: Text(j['title'] as String? ?? ''),
                              subtitle: Text('${j['companyName']} · ${j['location']}'),
                            ),
                          );
                        },
                      ),
              ],
            ),
    );
  }
}

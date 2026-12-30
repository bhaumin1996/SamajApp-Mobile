import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/language/label_provider.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: SamajApp()));
}

class SamajApp extends ConsumerWidget {
  const SamajApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final langState = ref.watch(languageProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: '52/22 Kadva Patel Samaj',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(languageCode: langState.languageCode),
      routerConfig: router,
    );
  }
}

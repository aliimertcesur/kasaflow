import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasaflow/core/router/app_router.dart';
import 'package:kasaflow/core/theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: KasaFlowApp()));
}

class KasaFlowApp extends ConsumerWidget {
  const KasaFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'KasaFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
    );
  }
}

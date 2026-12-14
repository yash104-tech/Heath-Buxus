import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/application/theme_mode_provider.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class HealthBuxusApp extends ConsumerWidget {
  const HealthBuxusApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Health Buxus',
      debugShowCheckedModeBanner: false,
      theme: HBTheme.light(),
      darkTheme: HBTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

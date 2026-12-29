import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme/app_theme.dart';
import 'viewmodels/navigation_viewmodel.dart';
import 'views/shell/navigation_shell.dart';

/// Root Material 3 widget for FresherForge.
class FresherForgeApp extends ConsumerWidget {
  const FresherForgeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(
      navigationViewModelProvider.select((state) => state.themeMode),
    );

    return MaterialApp(
      title: 'FresherForge',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const NavigationShell(),
    );
  }
}

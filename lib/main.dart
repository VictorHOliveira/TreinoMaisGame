import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:treino_mais/app/router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/services/theme_service.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/providers/auth_provider.dart';
import 'package:treino_mais/providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await StorageService.init();
  await initializeDateFormatting('pt_BR');

  final savedThemeId = StorageService().getTheme();
  final themeConfig = AppThemeConfig.getById(savedThemeId ?? 'dark');
  AppColors.setConfig(themeConfig);

  runApp(const ProviderScope(child: TreinoMaisApp()));
}

class TreinoMaisApp extends ConsumerWidget {
  const TreinoMaisApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(authSyncProvider);
    final router = ref.watch(routerProvider);
    final themeConfig = ref.watch(currentThemeProvider);

    AppColors.setConfig(themeConfig);

    return MaterialApp.router(
      title: 'Treino Mais',
      theme: AppTheme.fromConfig(themeConfig),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}

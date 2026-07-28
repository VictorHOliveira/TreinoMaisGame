import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:treino_mais/services/theme_service.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';

final themeIdProvider = StateNotifierProvider<ThemeIdNotifier, String>((ref) {
  return ThemeIdNotifier();
});

final gamificacaoAtivaProvider = StateProvider<bool>((ref) {
  return StorageService().getGamificacaoAtiva();
});

final currentThemeProvider = Provider<AppThemeConfig>((ref) {
  final id = ref.watch(themeIdProvider);
  return AppThemeConfig.getById(id);
});

class ThemeIdNotifier extends StateNotifier<String> {
  ThemeIdNotifier() : super('dark') {
    _carregar();
  }

  void _carregar() {
    final data = StorageService().getTheme();
    if (data != null) {
      state = data;
    }
  }

  Future<void> setTheme(String id) async {
    state = id;
    await StorageService().saveTheme(id);
    CloudSync().saveTheme(id);
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/providers/theme_provider.dart';
import 'package:treino_mais/services/theme_service.dart';
import 'package:treino_mais/services/sound_service.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';

class ConfiguracoesScreen extends ConsumerStatefulWidget {
  const ConfiguracoesScreen({super.key});

  @override
  ConsumerState<ConfiguracoesScreen> createState() => _ConfiguracoesScreenState();
}

class _ConfiguracoesScreenState extends ConsumerState<ConfiguracoesScreen> {
  late String _selectedSound;
  late String _selectedThemeId;

  @override
  void initState() {
    super.initState();
    _selectedSound = StorageService().getSound() ?? 'beep_digital';
    _selectedThemeId = StorageService().getTheme() ?? 'dark';
  }

  @override
  Widget build(BuildContext context) {
    final currentThemeConfig = ref.watch(currentThemeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Configuracoes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle('Gamificação'),
          const SizedBox(height: 8),
          Card(
            color: currentThemeConfig.card,
            margin: const EdgeInsets.only(bottom: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: currentThemeConfig.divider),
            ),
            child: SwitchListTile(
              title: Text(
                'Exibir elementos RPG',
                style: TextStyle(
                  color: currentThemeConfig.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                'Moedas, XP, níveis, missões, batalhas e loja',
                style: TextStyle(fontSize: 12, color: currentThemeConfig.textSecondary),
              ),
              secondary: Icon(Icons.videogame_asset, color: currentThemeConfig.primaria),
              value: ref.watch(gamificacaoAtivaProvider),
              onChanged: (v) {
                ref.read(gamificacaoAtivaProvider.notifier).state = v;
                StorageService().saveGamificacaoAtiva(v);
              },
              activeThumbColor: currentThemeConfig.primaria,
            ),
          ),

          const SizedBox(height: 24),

          _sectionTitle('Som de Descanso'),
          const SizedBox(height: 8),
          ...SoundService.sounds.entries.map((entry) {
            final isSelected = _selectedSound == entry.key;
            return Card(
              color: isSelected ? currentThemeConfig.primaria.withAlpha(30) : currentThemeConfig.card,
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected ? currentThemeConfig.primaria : currentThemeConfig.divider,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: ListTile(
                leading: Icon(
                  isSelected ? Icons.volume_up : Icons.volume_down,
                  color: isSelected ? currentThemeConfig.primaria : currentThemeConfig.textSecondary,
                ),
                title: Text(
                  entry.value,
                  style: TextStyle(
                    color: isSelected ? currentThemeConfig.primaria : currentThemeConfig.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.play_circle_outline, color: currentThemeConfig.primaria),
                      onPressed: () => SoundService().playPreview(entry.key),
                    ),
                    if (isSelected)
                      Icon(Icons.check_circle, color: currentThemeConfig.primaria),
                  ],
                ),
                onTap: () {
                  setState(() => _selectedSound = entry.key);
                },
              ),
            );
          }),

          const SizedBox(height: 24),

          _sectionTitle('Tema do App'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: AppThemeConfig.themes.map((t) {
              final isCurrent = t.id == _selectedThemeId;
              return GestureDetector(
                onTap: () => setState(() => _selectedThemeId = t.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 100,
                  height: 110,
                  decoration: BoxDecoration(
                    color: t.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isCurrent ? t.primaria : t.divider,
                      width: isCurrent ? 3 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: t.primaria,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(t.icon, color: Colors.white, size: 22),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        t.name,
                        style: TextStyle(
                          color: isCurrent ? t.primaria : t.textPrimary,
                          fontSize: 12,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      if (isCurrent)
                        Icon(Icons.check_circle, color: t.primaria, size: 16),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 32),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
        color: currentThemeConfig.fundo,
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _salvar,
            icon: const Icon(Icons.check_circle),
            label: const Text('SALVAR'),
            style: ElevatedButton.styleFrom(
              backgroundColor: currentThemeConfig.primaria,
              padding: const EdgeInsets.all(18),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _salvar() async {
    await StorageService().saveSound(_selectedSound);
    CloudSync().saveSound(_selectedSound);
    SoundService().setSound(_selectedSound);

    await ref.read(themeIdProvider.notifier).setTheme(_selectedThemeId);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configuracoes salvas!')),
      );
      Navigator.pop(context);
    }
  }

  Widget _sectionTitle(String text) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: AppColors.textSecondary,
      ),
    );
  }
}

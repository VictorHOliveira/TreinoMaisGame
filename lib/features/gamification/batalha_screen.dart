import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/battle.dart';
import 'package:treino_mais/models/gamification.dart';
import 'package:treino_mais/providers/battle_provider.dart';
import 'package:treino_mais/providers/gamification_provider.dart';

class BatalhaScreen extends ConsumerWidget {
  const BatalhaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressao = ref.watch(progressaoProvider);
    final gamificacao = ref.watch(gamificacaoProvider);
    final bioma = obterBiomaAtual(progressao);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Batalha'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(int.parse('0xFF${bioma.cor.substring(1)}')), AppColors.card],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(bioma.icone == 'camp' ? '🏕️' : bioma.icone == 'fitness' ? '🏋️' : bioma.icone == 'shield' ? '🏰' : '⚔️',
                      style: const TextStyle(fontSize: 48)),
                  const SizedBox(height: 8),
                  Text(bioma.nome,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Nível ${bioma.nivelMinimo}-${bioma.nivelMaximo}',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('INIMIGO', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(bioma.inimigo.icone == 'paw' ? '🐺' : bioma.inimigo.icone == 'flame' ? '🐉' : bioma.inimigo.icone == 'skull' ? '💀' : '👿',
                          style: const TextStyle(fontSize: 36)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(bioma.inimigo.nome, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('HP: ${bioma.inimigo.hp}  •  ATK: ${bioma.inimigo.ataque}',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('RECOMPENSAS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _recompensa('🪙', '${bioma.recompensas.moedas}', 'Moedas'),
                      _recompensa('⚡', '${bioma.recompensas.pe}', 'PE'),
                      if (bioma.recompensas.pontosAtributo > 0)
                        _recompensa('💪', '${bioma.recompensas.pontosAtributo}', 'Pontos'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _lutar(context, ref, gamificacao),
                icon: const Icon(Icons.sports_martial_arts),
                label: const Text('Lutar!'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  padding: const EdgeInsets.all(18),
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Batalhas vencidas: ${progressao.batalhasVencidas}',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _recompensa(String emoji, String valor, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(valor, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.ouro)),
        Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }

  void _lutar(BuildContext context, WidgetRef ref, Personagem personagem) {
    final result = ref.read(progressaoProvider.notifier).executarBatalha(personagem);
    final r = result.resultado;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(r.vitoria ? '🏆 Vitória!' : '💀 Derrota'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(r.vitoria
                ? 'Você derrotou o inimigo!'
                : 'O inimigo foi forte demais...'),
            if (r.vitoria) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('🪙 +${r.recompensas.moedas}', style: const TextStyle(color: AppColors.ouro)),
                  Text('⚡ +${r.recompensas.pe}', style: const TextStyle(color: AppColors.pe)),
                ],
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

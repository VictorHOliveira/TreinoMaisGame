import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/providers/treinos_provider.dart';

class IniciarTreinoScreen extends ConsumerWidget {
  const IniciarTreinoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final treinos = ref.watch(treinosProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Iniciar Treino'),
      ),
      body: treinos.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.fitness_center, size: 48, color: Colors.grey[600]),
                  const SizedBox(height: 12),
                  Text('Nenhum treino criado ainda',
                      style: TextStyle(fontSize: 14, color: Colors.grey[500])),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.push('/criar-treino'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaria),
                    child: const Text('Criar Treino'),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Selecione o treino para iniciar',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('${treinos.length} treino(s) disponível(is)',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.separated(
                      itemCount: treinos.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final treino = treinos[index];
                        return _TreinoCard(treino: treino);
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _TreinoCard extends StatelessWidget {
  final Treino treino;
  const _TreinoCard({required this.treino});

  @override
  Widget build(BuildContext context) {
    final dias = treino.diaSemana?.join(', ') ?? '';

    return GestureDetector(
      onTap: () => context.push('/treino/${treino.id}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaria.withAlpha(30),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(Icons.fitness_center, color: AppColors.primaria),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(treino.nome,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  if (dias.isNotEmpty)
                    Text(dias,
                        style: TextStyle(fontSize: 12, color: AppColors.primaria)),
                  Text('${treino.exercicios.length} exercício(s)',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.play_circle, color: AppColors.primaria, size: 28),
          ],
        ),
      ),
    );
  }
}

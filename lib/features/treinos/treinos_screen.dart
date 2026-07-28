import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/data/treinos_predefinidos.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/providers/treinos_provider.dart';

class TreinosScreen extends ConsumerWidget {
  const TreinosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final treinos = ref.watch(treinosProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Meus Treinos'),
        actions: [
          IconButton(
            onPressed: () => context.push('/criar-treino'),
            icon: Icon(Icons.add_circle, color: AppColors.primaria, size: 30),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (treinos.isNotEmpty) ...[
            ...treinos.map((treino) => _TreinoCard(
              treino: treino,
              onTap: () => context.push('/treino/${treino.id}'),
              onEdit: () => context.push('/criar-treino?id=${treino.id}'),
              onDelete: () => _confirmarDeletar(context, ref, treino),
            )),
            const SizedBox(height: 24),
          ],
          Text('Treinos Prontos', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('Modelos prontos para importar', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: treinosPreDefinidos.map((pre) {
              final jaImportado = treinos.any((t) => t.id == pre.id);
              final corNivel = AppColors.nivelCores[pre.nivel] ?? AppColors.primaria;
              return GestureDetector(
                onTap: () => context.push('/treino-predefinido/${pre.id}'),
                child: Container(
                  width: (MediaQuery.of(context).size.width - 44) / 2,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: jaImportado ? AppColors.primaria.withAlpha(10) : AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: jaImportado ? AppColors.primaria.withAlpha(60) : AppColors.divider,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: corNivel.withAlpha(30),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(_iconForNivel(pre.nivel), color: corNivel, size: 28),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pre.nome,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${pre.frequenciaSemanal}x/semana • ~${pre.duracaoEstimada}min',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                      if (jaImportado) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaria,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check, size: 12, color: Colors.white),
                              SizedBox(width: 4),
                              Text('Importado', style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  IconData _iconForNivel(String nivel) {
    switch (nivel) {
      case 'iniciante':
        return Icons.fitness_center;
      case 'intermediario':
        return Icons.sports_gymnastics;
      case 'avancado':
        return Icons.whatshot;
      default:
        return Icons.fitness_center;
    }
  }

  void _confirmarDeletar(BuildContext context, WidgetRef ref, Treino treino) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Deletar treino'),
        content: Text('Deletar "${treino.nome}"? Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              ref.read(treinosProvider.notifier).removerTreino(treino.id);
              Navigator.pop(ctx);
            },
            child: const Text('Deletar', style: TextStyle(color: AppColors.erro)),
          ),
        ],
      ),
    );
  }
}

class _TreinoCard extends StatelessWidget {
  final Treino treino;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TreinoCard({
    required this.treino,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dias = treino.diaSemana?.join(', ') ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaria.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.fitness_center, color: AppColors.primaria),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(treino.nome,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      '${treino.exercicios.length} exercício(s)${dias.isNotEmpty ? ' • $dias' : ''}',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEdit,
                icon: Icon(Icons.edit, color: AppColors.primaria, size: 20),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, color: AppColors.erro, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

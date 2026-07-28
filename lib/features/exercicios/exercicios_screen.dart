import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';
import 'package:treino_mais/widgets/exercicio/exercicio_card.dart';

class ExerciciosScreen extends ConsumerStatefulWidget {
  const ExerciciosScreen({super.key});

  @override
  ConsumerState<ExerciciosScreen> createState() => _ExerciciosScreenState();
}

class _ExerciciosScreenState extends ConsumerState<ExerciciosScreen> {
  String _busca = '';
  String? _musculoFiltro;

  @override
  Widget build(BuildContext context) {
    final exercicios = ref.watch(exerciciosProvider);
    final filtrados = exercicios.where((e) {
      if (_musculoFiltro != null && e.musculo != _musculoFiltro) return false;
      if (_busca.isNotEmpty) {
        final lower = _busca.toLowerCase();
        return e.nome.toLowerCase().contains(lower) ||
            e.musculo.toLowerCase().contains(lower);
      }
      return true;
    }).toList();

    final grupos = exercicios.map((e) => e.musculo).toSet().toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercícios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/criar-exercicio'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              onChanged: (v) => setState(() => _busca = v),
              decoration: InputDecoration(
                hintText: 'Buscar exercício...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _busca.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _busca = ''),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: grupos.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                if (index == 0) {
                  final selected = _musculoFiltro == null;
                  return FilterChip(
                    label: const Text('Todos'),
                    selected: selected,
                    onSelected: (_) => setState(() => _musculoFiltro = null),
                    selectedColor: AppColors.primaria,
                    backgroundColor: AppColors.card,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.textSecondary,
                    ),
                  );
                }
                final grupo = grupos[index - 1];
                final selected = _musculoFiltro == grupo;
                final cor = ExerciciosNotifier.corGrupoMuscular(grupo);
                return FilterChip(
                  label: Text(grupo),
                  selected: selected,
                  onSelected: (_) =>
                      setState(() => _musculoFiltro = selected ? null : grupo),
                  selectedColor: cor,
                  backgroundColor: AppColors.card,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textSecondary,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  '${filtrados.length} exercício${filtrados.length != 1 ? 's' : ''}',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => context.push('/criar-exercicio'),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Criar'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaria,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtrados.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off, size: 64, color: AppColors.textSecondary),
                        SizedBox(height: 16),
                        Text(
                          'Nenhum exercício encontrado',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtrados.length,
                    itemBuilder: (context, index) {
                      final ex = filtrados[index];
                      return ExercicioCard(
                        exercicio: ex,
                        onTap: () => context.push('/exercicios/${ex.id}'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

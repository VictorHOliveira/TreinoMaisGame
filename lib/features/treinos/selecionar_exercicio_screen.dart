import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';
import 'package:treino_mais/widgets/exercicio/exercicio_card.dart';

class SelecionarExercicioScreen extends ConsumerStatefulWidget {
  const SelecionarExercicioScreen({super.key});

  @override
  ConsumerState<SelecionarExercicioScreen> createState() => _SelecionarExercicioScreenState();
}

class _SelecionarExercicioScreenState extends ConsumerState<SelecionarExercicioScreen> {
  String _busca = '';
  String? _musculoFiltro;
  final Set<String> _selectedIds = {};

  @override
  Widget build(BuildContext context) {
    final exercicios = ref.watch(exerciciosProvider);
    final filtrados = exercicios.where((e) {
      if (_musculoFiltro != null && e.musculo != _musculoFiltro) return false;
      if (_busca.isNotEmpty) {
        final lower = _busca.toLowerCase();
        return e.nome.toLowerCase().contains(lower) || e.musculo.toLowerCase().contains(lower);
      }
      return true;
    }).toList();

    final grupos = exercicios.map((e) => e.musculo).toSet().toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIds.isEmpty
            ? 'Selecionar Exercício'
            : '${_selectedIds.length} selecionado(s)'),
        actions: [
          if (_selectedIds.isNotEmpty)
            TextButton(
              onPressed: () => context.pop(_selectedIds.toList()),
              child: Text(
                'ADICIONAR',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Criar exercício',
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
                final cor = AppColors.muscleColors[grupo] ?? AppColors.primaria;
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
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filtrados.length,
              itemBuilder: (context, index) {
                final ex = filtrados[index];
                final isSelected = _selectedIds.contains(ex.id);
                return ExercicioCard(
                  exercicio: ex,
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedIds.remove(ex.id);
                      } else {
                        _selectedIds.add(ex.id);
                      }
                    });
                  },
                  trailing: Icon(
                    isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: isSelected ? AppColors.primaria : AppColors.textSecondary,
                    size: 26,
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomSheet: _selectedIds.isNotEmpty
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
              color: AppColors.fundo,
              child: ElevatedButton.icon(
                onPressed: () => context.pop(_selectedIds.toList()),
                icon: const Icon(Icons.add_circle),
                label: Text('ADICIONAR (${_selectedIds.length})'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaria,
                  padding: const EdgeInsets.all(16),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            )
          : null,
    );
  }
}

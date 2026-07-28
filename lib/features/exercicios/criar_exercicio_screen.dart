import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';

class CriarExercicioScreen extends ConsumerStatefulWidget {
  final String? editId;
  const CriarExercicioScreen({super.key, this.editId});

  @override
  ConsumerState<CriarExercicioScreen> createState() => _CriarExercicioScreenState();
}

class _CriarExercicioScreenState extends ConsumerState<CriarExercicioScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _equipamentoController = TextEditingController();
  final _imageUrlController = TextEditingController();
  String? _musculoSelecionado;
  bool _salvando = false;

  bool get _isEditing => widget.editId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final ex = ref.read(exerciciosProvider.notifier).obterPorId(widget.editId!);
      if (ex != null) {
        _nomeController.text = ex.nome;
        _descricaoController.text = ex.descricao;
        _equipamentoController.text = ex.equipamento ?? '';
        _imageUrlController.text = ex.imageUrl ?? '';
        _musculoSelecionado = ex.musculo;
      }
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    _equipamentoController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grupos = ref.watch(exerciciosProvider).map((e) => e.musculo).toSet().toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Exercício' : 'Criar Exercício'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nomeController,
              decoration: const InputDecoration(labelText: 'Nome *'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Obrigatório' : null,
            ),
            const SizedBox(height: 16),
            Text(
              'Grupo Muscular *',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: grupos.map((grupo) {
                final selected = _musculoSelecionado == grupo;
                final cor = ExerciciosNotifier.corGrupoMuscular(grupo);
                return ChoiceChip(
                  label: Text(grupo),
                  selected: selected,
                  onSelected: (_) => setState(() => _musculoSelecionado = grupo),
                  selectedColor: cor,
                  backgroundColor: AppColors.card,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textSecondary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _equipamentoController,
              decoration: const InputDecoration(
                labelText: 'Equipamento',
                hintText: 'Ex: Halteres, Barra, Peso do Corpo',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descricaoController,
              decoration: const InputDecoration(
                labelText: 'Descrição',
                hintText: 'Instruções ou detalhes do exercício',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _imageUrlController,
              decoration: const InputDecoration(
                labelText: 'URL da Imagem/GIF',
                hintText: 'https://...',
              ),
            ),
            if (_imageUrlController.text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    _imageUrlController.text,
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      height: 60,
                      color: AppColors.card,
                      child: Center(
                        child: Text('Erro ao carregar imagem', style: TextStyle(color: AppColors.textSecondary)),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _salvando ? null : _salvar,
              child: _salvando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(_isEditing ? 'Salvar Alterações' : 'Criar Exercício'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_musculoSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione um grupo muscular')),
      );
      return;
    }

    setState(() => _salvando = true);

    final notifier = ref.read(exerciciosProvider.notifier);
    final desc = _descricaoController.text.trim();
    final equip = _equipamentoController.text.trim();
    final img = _imageUrlController.text.trim();

    if (_isEditing) {
      await notifier.editarExercicioPersonalizado(
        id: widget.editId!,
        nome: _nomeController.text.trim(),
        musculo: _musculoSelecionado!,
        descricao: desc.isEmpty ? 'Exercício personalizado' : desc,
        equipamento: equip.isEmpty ? null : equip,
        imageUrl: img.isEmpty ? null : img,
      );
    } else {
      await notifier.criarExercicioPersonalizado(
        nome: _nomeController.text.trim(),
        musculo: _musculoSelecionado!,
        descricao: desc.isEmpty ? 'Exercício personalizado' : desc,
        equipamento: equip.isEmpty ? null : equip,
        imageUrl: img.isEmpty ? null : img,
      );
    }

    if (mounted) context.pop();
  }
}

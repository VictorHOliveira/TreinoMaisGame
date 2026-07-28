import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/perfil.dart';
import 'package:treino_mais/providers/cardio_provider.dart';
import 'package:treino_mais/providers/missions_provider.dart';
import 'package:treino_mais/providers/theme_provider.dart';

const _tiposCardio = [
  (tipo: TipoCardio.corrida, label: 'Corrida', icon: Icons.directions_run),
  (tipo: TipoCardio.bicicleta, label: 'Ciclismo', icon: Icons.pedal_bike),
  (tipo: TipoCardio.natacao, label: 'Natação', icon: Icons.pool),
  (tipo: TipoCardio.caminhada, label: 'Caminhada', icon: Icons.directions_walk),
  (tipo: TipoCardio.eliptico, label: 'Elíptico', icon: Icons.fitness_center),
  (tipo: TipoCardio.pularCorda, label: 'Pular Corda', icon: Icons.sports_gymnastics),
  (tipo: TipoCardio.bikeErgometrica, label: 'Bike Erg.', icon: Icons.directions_bike),
  (tipo: TipoCardio.outro, label: 'Outro', icon: Icons.edit),
];

class AdicionarCardioScreen extends ConsumerStatefulWidget {
  const AdicionarCardioScreen({super.key});

  @override
  ConsumerState<AdicionarCardioScreen> createState() => _AdicionarCardioScreenState();
}

class _AdicionarCardioScreenState extends ConsumerState<AdicionarCardioScreen> {
  TipoCardio _tipoSelecionado = TipoCardio.corrida;
  final _tipoOutroCtrl = TextEditingController();
  final _duracaoCtrl = TextEditingController();
  final _caloriasCtrl = TextEditingController();
  final _distanciaCtrl = TextEditingController();
  final _observacaoCtrl = TextEditingController();

  @override
  void dispose() {
    _tipoOutroCtrl.dispose();
    _duracaoCtrl.dispose();
    _caloriasCtrl.dispose();
    _distanciaCtrl.dispose();
    _observacaoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/cardio'),
        ),
        title: const Text('Adicionar Cardio'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Preencha os dados do seu treino cardio.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            Text('TIPO DE CARDIO',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _tiposCardio.map((t) {
                final sel = _tipoSelecionado == t.tipo;
                return GestureDetector(
                  onTap: () => setState(() => _tipoSelecionado = t.tipo),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.erro : AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sel ? AppColors.erro : AppColors.divider),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(t.icon, size: 16, color: sel ? Colors.white : AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(t.label,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: sel ? Colors.white : AppColors.textSecondary)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            if (_tipoSelecionado == TipoCardio.outro) ...[
              const SizedBox(height: 16),
              Text('QUAL?',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
              const SizedBox(height: 8),
              TextField(
                controller: _tipoOutroCtrl,
                style: const TextStyle(fontSize: 16),
                decoration: _inputDecoration('Ex: Remo, Crossfit...'),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('DURAÇÃO (min)',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _duracaoCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontSize: 16),
                        decoration: _inputDecoration('30'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CALORIAS',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _caloriasCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontSize: 16),
                        decoration: _inputDecoration('250'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('DISTÂNCIA (km) — opcional',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
            const SizedBox(height: 8),
            TextField(
              controller: _distanciaCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 16),
              decoration: _inputDecoration('Ex: 5.2'),
            ),
            const SizedBox(height: 16),
            Text('OBSERVAÇÃO — opcional',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
            const SizedBox(height: 8),
            TextField(
              controller: _observacaoCtrl,
              maxLines: 3,
              style: const TextStyle(fontSize: 16),
              decoration: _inputDecoration('Ex: Foi pesado, mas consegui!'),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _salvar,
                icon: const Icon(Icons.check_circle, size: 22),
                label: const Text('Salvar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.sucesso,
                  padding: const EdgeInsets.all(18),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF555555)),
      filled: true,
      fillColor: AppColors.card,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.divider)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.divider)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.primaria)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Future<void> _salvar() async {
    final duracao = int.tryParse(_duracaoCtrl.text);
    if (duracao == null || duracao < 1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Duração deve ser no mínimo 1 minuto')));
      return;
    }

    await ref.read(cardioProvider.notifier).adicionar(
          tipo: _tipoSelecionado,
          duracaoMinutos: duracao,
          calorias: int.tryParse(_caloriasCtrl.text) ?? 0,
          distanciaKm: double.tryParse(_distanciaCtrl.text),
          tipoOutro: _tipoSelecionado == TipoCardio.outro ? _tipoOutroCtrl.text : null,
          observacao: _observacaoCtrl.text.isEmpty ? null : _observacaoCtrl.text,
        );

    if (mounted) {
      if (ref.read(gamificacaoAtivaProvider)) {
        ref.read(missoesProvider.notifier).atualizarProgresso();
      }
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cardio registrado!')));
      context.go('/cardio');
    }
  }
}

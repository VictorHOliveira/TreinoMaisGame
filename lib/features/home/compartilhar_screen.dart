import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/providers/treinos_provider.dart';
import 'package:treino_mais/providers/medidas_provider.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';
import 'package:treino_mais/providers/gamification_provider.dart';
import 'package:treino_mais/providers/theme_provider.dart';

class CompartilharScreen extends ConsumerStatefulWidget {
  const CompartilharScreen({super.key});

  @override
  ConsumerState<CompartilharScreen> createState() => _CompartilharScreenState();
}

class _CompartilharScreenState extends ConsumerState<CompartilharScreen> {
  final GlobalKey _cardKey = GlobalKey();
  String _tipoCardSelecionado = '';
  bool _compartilhando = false;

  @override
  Widget build(BuildContext context) {
    final historico = ref.watch(historicoProvider);
    final perfil = ref.watch(perfilProvider);
    final exercicios = ref.watch(exerciciosProvider);
    final personagem = ref.watch(gamificacaoProvider);

    final ordenado = [...historico]
      ..sort((a, b) => b.dataExecucao.compareTo(a.dataExecucao));

    final treinoMaisRecente = ordenado.firstOrNull;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Compartilhar'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Escolha o card que você quer compartilhar',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            _buildOpcoesCard(),
            const SizedBox(height: 20),
            if (_tipoCardSelecionado.isNotEmpty) ...[
              RepaintBoundary(
                key: _cardKey,
                child: _buildCardSelecionado(
                  historico: ordenado,
                  perfil: perfil,
                  exercicios: exercicios,
                  personagem: personagem,
                  treinoMaisRecente: treinoMaisRecente,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _compartilhando ? null : _compartilharImagem,
                  icon: _compartilhando
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.share),
                  label: Text(_compartilhando ? 'Gerando imagem...' : 'Compartilhar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaria,
                    padding: const EdgeInsets.all(16),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOpcoesCard() {
    final opcoes = [
      _CardOpcao(id: 'treino', titulo: 'Treino Concluído', descricao: 'Resumo do treino que você finalizou', icon: Icons.check_circle, cor: AppColors.sucesso),
      _CardOpcao(id: 'comparativo', titulo: 'Comparativo', descricao: 'Hoje vs último treino do mesmo nome', icon: Icons.bar_chart, cor: AppColors.primaria),
      _CardOpcao(id: 'recordes', titulo: 'Recordes', descricao: 'Recordes batidos nesta sessão', icon: Icons.emoji_events, cor: AppColors.ouro),
      _CardOpcao(id: 'semanal', titulo: 'Resumo da Semana', descricao: 'Treinos, volume, água e cardio da semana', icon: Icons.calendar_view_week, cor: AppColors.primaria),
    ];

    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: opcoes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final op = opcoes[index];
          final selecionado = _tipoCardSelecionado == op.id;
          return GestureDetector(
            onTap: () => setState(() => _tipoCardSelecionado = op.id),
            child: Container(
              width: 150,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selecionado ? op.cor : AppColors.divider,
                  width: selecionado ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: op.cor.withAlpha(30),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(op.icon, color: op.cor, size: 26),
                  ),
                  const SizedBox(height: 10),
                  Text(op.titulo, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(op.descricao, style: TextStyle(fontSize: 10, color: AppColors.textSecondary), textAlign: TextAlign.center, maxLines: 2),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCardSelecionado({
    required List<TreinoCompleto> historico,
    required dynamic perfil,
    required List<dynamic> exercicios,
    required dynamic personagem,
    required TreinoCompleto? treinoMaisRecente,
  }) {
    try {
      switch (_tipoCardSelecionado) {
        case 'treino':
          return _buildCardTreinoConcluido(treinoMaisRecente, perfil, exercicios);
        case 'comparativo':
          return _buildCardComparativo(historico, perfil, exercicios);
        case 'recordes':
          return _buildCardRecordes(historico, perfil, exercicios);
        case 'semanal':
          return _buildCardSemanal(historico, perfil, exercicios, personagem);
        default:
          return const SizedBox.shrink();
      }
    } catch (e) {
      return _buildBaseCard(children: [
        Center(child: Text('Erro ao carregar card', style: TextStyle(color: AppColors.textSecondary))),
      ]);
    }
  }

  Widget _buildBaseCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D1B2A), Color(0xFF1B2838), Color(0xFF16213E)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaria.withAlpha(80), width: 1.5),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [AppColors.primaria, const Color(0xFF8B5CF6)]),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.fitness_center, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('TREINO MAIS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2, color: AppColors.primaria)),
                    Text(DateFormat("dd/MM/yyyy").format(DateTime.now()), style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
          const SizedBox(height: 16),
          Center(
            child: Text('Treine com consistência!', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }

  Widget _buildCardTreinoConcluido(TreinoCompleto? treino, dynamic perfil, List<dynamic> exercicios) {
    if (treino == null) {
      return _buildBaseCard(children: [
        Center(child: Text('Nenhum treino registrado', style: TextStyle(color: AppColors.textSecondary))),
      ]);
    }

    int totalSeries = 0;
    double volumeTotal = 0;
    for (final ex in treino.exercicios) {
      totalSeries += ex.series.length;
      for (final s in ex.series) {
        volumeTotal += s.cargas * s.repeticoes;
      }
    }

    return _buildBaseCard(children: [
      Text('TREINO CONCLUÍDO', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: AppColors.sucesso)),
      const SizedBox(height: 8),
      Text(treino.treino.nome, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      Text(DateFormat('dd/MM/yyyy • HH:mm').format(DateTime.tryParse(treino.dataExecucao) ?? DateTime.now()),
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      const SizedBox(height: 12),
      Row(
        children: [
          _statMini(Icons.timer, '${treino.duracao ~/ 60}min', 'Duração'),
          const SizedBox(width: 12),
          _statMini(Icons.fitness_center, '${treino.exercicios.length}', 'Exercícios'),
          const SizedBox(width: 12),
          _statMini(Icons.layers, '$totalSeries', 'Séries'),
          const SizedBox(width: 12),
          _statMini(Icons.monitor_weight_outlined, '${volumeTotal.toStringAsFixed(0)}kg', 'Volume'),
        ],
      ),
      const SizedBox(height: 12),
      ...treino.exercicios.map((ex) {
        final match = exercicios.where((e) => e.id == ex.exercicioId).firstOrNull;
        final nome = (match as dynamic)?.nome ?? ex.exercicioId;
        final vol = ex.series.fold<double>(0, (s, serie) => s + serie.cargas * serie.repeticoes);
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Expanded(child: Text(nome, style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
              Text('${vol.toStringAsFixed(0)}kg', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaria)),
            ],
          ),
        );
      }),
    ]);
  }

  Widget _buildCardComparativo(List<TreinoCompleto> historico, dynamic perfil, List<dynamic> exercicios) {
    if (historico.length < 2) {
      return _buildBaseCard(children: [
        Center(child: Text('Precisa de pelo menos 2 treinos', style: TextStyle(color: AppColors.textSecondary))),
      ]);
    }

    final atual = historico.first;
    final antigo = historico.where((h) => h.treino.nome == atual.treino.nome && h.dataExecucao != atual.dataExecucao).firstOrNull;

    double volAtual = 0;
    for (final ex in atual.exercicios) {
      for (final s in ex.series) volAtual += s.cargas * s.repeticoes;
    }

    double volAntigo = 0;
    if (antigo != null) {
      for (final ex in antigo.exercicios) {
        for (final s in ex.series) volAntigo += s.cargas * s.repeticoes;
      }
    }

    final variacao = volAntigo > 0 ? ((volAtual - volAntigo) / volAntigo * 100) : 0.0;
    final subiu = variacao >= 0;

    return _buildBaseCard(children: [
      Text('COMPARATIVO', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: AppColors.primaria)),
      const SizedBox(height: 8),
      Text(atual.treino.nome, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(child: _comparativoCol('Anterior', volAntigo, antigo != null ? DateFormat('dd/MM').format(DateTime.tryParse(antigo.dataExecucao) ?? DateTime.now()) : '-')),
          Icon(Icons.arrow_forward, color: AppColors.textSecondary, size: 20),
          Expanded(child: _comparativoCol('Atual', volAtual, DateFormat('dd/MM').format(DateTime.tryParse(atual.dataExecucao) ?? DateTime.now()))),
        ],
      ),
      const SizedBox(height: 8),
      Center(
        child: Text(
          '${subiu ? '▲' : '▼'} ${variacao.abs().toStringAsFixed(1)}% volume',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: subiu ? AppColors.sucesso : AppColors.erro),
        ),
      ),
    ]);
  }

  Widget _comparativoCol(String label, double volume, String data) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        Text('${volume.toStringAsFixed(0)}kg', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(data, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildCardRecordes(List<TreinoCompleto> historico, dynamic perfil, List<dynamic> exercicios) {
    final recente = historico.firstOrNull;
    if (recente == null) {
      return _buildBaseCard(children: [
        Center(child: Text('Nenhum treino registrado', style: TextStyle(color: AppColors.textSecondary))),
      ]);
    }

    final recordes = <Map<String, dynamic>>[];
    for (final ex in recente.exercicios) {
      if (ex.series.isEmpty) continue;
      final melhorSerie = ex.series.reduce((a, b) => a.cargas > b.cargas ? a : b);
      final match = exercicios.where((e) => e.id == ex.exercicioId).firstOrNull;
      final nome = (match as dynamic)?.nome ?? ex.exercicioId;
      recordes.add({'nome': nome, 'cargas': melhorSerie.cargas, 'reps': melhorSerie.repeticoes});
    }

    return _buildBaseCard(children: [
      Text('RECORDES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: AppColors.ouro)),
      const SizedBox(height: 8),
      Text('Melhores séries de ${recente.treino.nome}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      ...recordes.map((r) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Icon(Icons.emoji_events, size: 14, color: AppColors.ouro),
            const SizedBox(width: 8),
            Expanded(child: Text(r['nome'] as String, style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
            Text('${(r['cargas'] as double).toStringAsFixed(0)}kg × ${r['reps']} reps',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.ouro)),
          ],
        ),
      )),
    ]);
  }

  Widget _buildCardSemanal(List<TreinoCompleto> historico, dynamic perfil, List<dynamic> exercicios, dynamic personagem) {
    final now = DateTime.now();
    final day = now.weekday;
    final segunda = now.subtract(Duration(days: day - 1));
    final segundaStr = DateFormat('yyyy-MM-dd').format(segunda);
    final hojeStr = DateFormat('yyyy-MM-dd').format(now);

    final histSemana = historico.where((h) {
      final d = h.dataExecucao.split('T')[0];
      return d.compareTo(segundaStr) >= 0 && d.compareTo(hojeStr) <= 0;
    }).toList();

    int volumeSemana = 0;
    for (final h in histSemana) {
      for (final ex in h.exercicios) {
        for (final s in ex.series) volumeSemana += (s.cargas * s.repeticoes).round();
      }
    }

    final diasTreinados = <bool>[];
    for (int i = 0; i < 7; i++) {
      final d = segunda.add(Duration(days: i));
      final dStr = DateFormat('yyyy-MM-dd').format(d);
      diasTreinados.add(histSemana.any((h) => h.dataExecucao.split('T')[0] == dStr));
    }

    return _buildBaseCard(children: [
      Text('RESUMO DA SEMANA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: AppColors.primaria)),
      const SizedBox(height: 12),
      Row(
        children: [
          _statMini(Icons.fitness_center, '${histSemana.length}', 'Treinos'),
          const SizedBox(width: 12),
          _statMini(Icons.monitor_weight_outlined, '${volumeSemana}kg', 'Volume'),
          const SizedBox(width: 12),
          if (ref.watch(gamificacaoAtivaProvider))
            _statMini(Icons.local_fire_department, '${personagem.streak}', 'Streak'),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(7, (i) {
          final labels = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
          return Container(
            width: 32,
            height: 32,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: diasTreinados[i] ? AppColors.sucesso : AppColors.card,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: diasTreinados[i] ? AppColors.sucesso : AppColors.divider),
            ),
            child: Center(
              child: Text(labels[i], style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: diasTreinados[i] ? Colors.white : AppColors.textSecondary)),
            ),
          );
        }),
      ),
    ]);
  }

  Widget _statMini(IconData icon, String valor, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, size: 14, color: AppColors.primaria),
            const SizedBox(height: 4),
            Text(valor, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(label, style: TextStyle(fontSize: 8, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Future<void> _compartilharImagem() async {
    setState(() => _compartilhando = true);
    try {
      final boundary = _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/treino_mais_compartilhar.png');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'image/png')],
        text: 'Meu resumo do Treino Mais!',
      );
    } finally {
      if (mounted) setState(() => _compartilhando = false);
    }
  }
}

class _CardOpcao {
  final String id;
  final String titulo;
  final String descricao;
  final IconData icon;
  final Color cor;

  const _CardOpcao({
    required this.id,
    required this.titulo,
    required this.descricao,
    required this.icon,
    required this.cor,
  });
}

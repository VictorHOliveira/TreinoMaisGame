import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/providers/treinos_provider.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';
import 'package:treino_mais/services/storage_service.dart';

class GraficosScreen extends ConsumerStatefulWidget {
  const GraficosScreen({super.key});

  @override
  ConsumerState<GraficosScreen> createState() => _GraficosScreenState();
}

class _GraficosScreenState extends ConsumerState<GraficosScreen> {
  int _dias = 30;
  String? _exercicioFiltroId;
  String? _grupoMuscularFiltro;

  @override
  void initState() {
    super.initState();
    final saved = StorageService().getGraficosFiltros();
    _exercicioFiltroId = saved?['exercicioId'] as String?;
    _grupoMuscularFiltro = saved?['grupoMuscular'] as String?;
  }

  void _salvarFiltros() {
    StorageService().saveGraficosFiltros({
      'exercicioId': _exercicioFiltroId,
      'grupoMuscular': _grupoMuscularFiltro,
    });
  }

  @override
  Widget build(BuildContext context) {
    final historico = ref.watch(historicoProvider);
    final exercicios = ref.watch(exerciciosProvider);

    final cutoff = DateTime.now().subtract(Duration(days: _dias));
    final filtrados = historico.where((h) {
      final data = DateTime.tryParse(h.dataExecucao);
      return data != null && data.isAfter(cutoff);
    }).toList()
      ..sort((a, b) => a.dataExecucao.compareTo(b.dataExecucao));

    final resumo = _calcularResumo(filtrados);
    final exerciciosNoHistorico = _exerciciosNoHistorico(filtrados, exercicios);
    final gruposNoHistorico = _gruposNoHistorico(filtrados, exercicios);

    final nomeExercicioFiltro = _exercicioFiltroId != null
        ? exerciciosNoHistorico.where((e) => e['id'] == _exercicioFiltroId).map((e) => e['nome']).firstOrNull
        : null;

    final nomeGrupoFiltro = _grupoMuscularFiltro;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Gráficos'),
      ),
      body: filtrados.isEmpty
          ? _buildVazio()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFiltroPeriodo(),
                  const SizedBox(height: 16),
                  _buildResumo(resumo),
                  const SizedBox(height: 24),
                  _buildSecao('VOLUME POR TREINO', _buildGraficoVolume(filtrados)),
                  const SizedBox(height: 24),
                  _buildSecao('SÉRIES POR TREINO', _buildGraficoSeries(filtrados)),
                  const SizedBox(height: 24),
                  _buildSecaoComFiltro(
                    titulo: 'CARGA MÁXIMA POR EXERCÍCIO',
                    filtroLabel: nomeExercicioFiltro,
                    onFiltroTap: () => _abrirFiltroExercicio(exerciciosNoHistorico),
                    child: _buildGraficoCarga(filtrados, exercicios),
                  ),
                  const SizedBox(height: 24),
                  _buildSecaoComFiltro(
                    titulo: 'GRUPOS MUSCULARES',
                    filtroLabel: nomeGrupoFiltro,
                    onFiltroTap: () => _abrirFiltroGrupoMuscular(gruposNoHistorico),
                    child: _grupoMuscularFiltro != null
                        ? _buildCargasMaximasGrupo(filtrados, exercicios)
                        : Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: Text(
                                'Selecione um grupo muscular',
                                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildVazio() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bar_chart, size: 64, color: Colors.grey[600]),
          const SizedBox(height: 12),
          Text('Nenhum treino no período', style: TextStyle(fontSize: 16, color: Colors.grey[500])),
          const SizedBox(height: 8),
          Text('Complete treinos para ver seus gráficos', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildFiltroPeriodo() {
    final opcoes = [7, 15, 30];
    return Row(
      children: [
        ...opcoes.map((d) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text('${d}d'),
                selected: _dias == d,
                selectedColor: AppColors.primaria.withAlpha(30),
                labelStyle: TextStyle(
                  color: _dias == d ? AppColors.primaria : AppColors.textSecondary,
                  fontWeight: _dias == d ? FontWeight.bold : FontWeight.normal,
                ),
                side: BorderSide(
                  color: _dias == d ? AppColors.primaria : AppColors.divider,
                ),
                onSelected: (_) => setState(() => _dias = d),
              ),
            )),
        ChoiceChip(
          label: const Text('Personalizado'),
          selected: !opcoes.contains(_dias),
          selectedColor: AppColors.primaria.withAlpha(30),
          avatar: Icon(Icons.calendar_today, size: 16,
              color: !opcoes.contains(_dias) ? AppColors.primaria : AppColors.textSecondary),
          labelStyle: TextStyle(
            color: !opcoes.contains(_dias) ? AppColors.primaria : AppColors.textSecondary,
            fontWeight: !opcoes.contains(_dias) ? FontWeight.bold : FontWeight.normal,
          ),
          side: BorderSide(
            color: !opcoes.contains(_dias) ? AppColors.primaria : AppColors.divider,
          ),
          onSelected: (_) => _escolherDataCustom(),
        ),
      ],
    );
  }

  Future<void> _escolherDataCustom() async {
    final agora = DateTime.now();
    final inicio = await showDatePicker(
      context: context,
      initialDate: agora.subtract(Duration(days: _dias)),
      firstDate: agora.subtract(const Duration(days: 365)),
      lastDate: agora,
    );
    if (inicio != null && mounted) {
      setState(() => _dias = agora.difference(inicio).inDays + 1);
    }
  }

  Widget _buildResumo(_ResumoGrafico resumo) {
    return Row(
      children: [
        _miniStat(Icons.fitness_center, '${resumo.totalTreinos}', 'Treinos'),
        const SizedBox(width: 8),
        _miniStat(Icons.layers, '${resumo.totalSeries}', 'Séries'),
        const SizedBox(width: 8),
        _miniStat(Icons.monitor_weight_outlined, '${resumo.totalVolume.toStringAsFixed(0)}kg', 'Volume'),
        const SizedBox(width: 8),
        _miniStat(Icons.speed, '${resumo.treinosPorSemana.toStringAsFixed(1)}/sem', 'Freq.'),
      ],
    );
  }

  Widget _miniStat(IconData icon, String valor, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: AppColors.primaria),
            const SizedBox(height: 4),
            Text(valor, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildSecao(String titulo, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: child,
        ),
      ],
    );
  }

  Widget _buildSecaoComFiltro({
    required String titulo,
    required String? filtroLabel,
    required VoidCallback onFiltroTap,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                titulo,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: AppColors.textSecondary),
              ),
            ),
            GestureDetector(
              onTap: onFiltroTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: filtroLabel != null ? AppColors.primaria.withAlpha(25) : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: filtroLabel != null ? AppColors.primaria : const Color(0xFF444444),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.filter_list, size: 16, color: filtroLabel != null ? AppColors.primaria : AppColors.textSecondary),
                    if (filtroLabel != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        filtroLabel!.length > 18 ? '${filtroLabel!.substring(0, 18)}..' : filtroLabel!,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primaria),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (titulo.contains('CARGA')) {
                              _exercicioFiltroId = null;
                            } else {
                              _grupoMuscularFiltro = null;
                            }
                          });
                          _salvarFiltros();
                        },
                        child: Icon(Icons.close, size: 14, color: AppColors.primaria),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: child,
        ),
      ],
    );
  }

  List<Map<String, String>> _exerciciosNoHistorico(List<TreinoCompleto> dados, List<Exercicio> exercicios) {
    final vistos = <String>{};
    final resultado = <Map<String, String>>[];
    for (final t in dados) {
      for (final ex in t.exercicios) {
        if (vistos.contains(ex.exercicioId)) continue;
        vistos.add(ex.exercicioId);
        final info = exercicios.where((e) => e.id == ex.exercicioId).firstOrNull;
        resultado.add({'id': ex.exercicioId, 'nome': info?.nome ?? ex.exercicioId});
      }
    }
    resultado.sort((a, b) => (a['nome'] ?? '').compareTo(b['nome'] ?? ''));
    return resultado;
  }

  List<Map<String, String>> _gruposNoHistorico(List<TreinoCompleto> dados, List<Exercicio> exercicios) {
    final vistos = <String>{};
    final resultado = <Map<String, String>>[];
    for (final t in dados) {
      for (final ex in t.exercicios) {
        final info = exercicios.where((e) => e.id == ex.exercicioId).firstOrNull;
        final musculo = info?.musculo ?? 'Outro';
        if (vistos.contains(musculo)) continue;
        vistos.add(musculo);
        resultado.add({'id': musculo, 'nome': musculo});
      }
    }
    resultado.sort((a, b) => (a['nome'] ?? '').compareTo(b['nome'] ?? ''));
    return resultado;
  }

  void _abrirFiltroExercicio(List<Map<String, String>> opcoes) {
    _abrirFiltroPopup(
      titulo: 'Exercício',
      opcoes: opcoes,
      selecionado: _exercicioFiltroId,
      onSelecionado: (id) {
        setState(() => _exercicioFiltroId = id);
        _salvarFiltros();
      },
    );
  }

  void _abrirFiltroGrupoMuscular(List<Map<String, String>> opcoes) {
    _abrirFiltroPopup(
      titulo: 'Grupo Muscular',
      opcoes: opcoes,
      selecionado: _grupoMuscularFiltro,
      onSelecionado: (id) {
        setState(() => _grupoMuscularFiltro = id);
        _salvarFiltros();
      },
      corBuilder: (id) => AppColors.muscleColors[id] ?? AppColors.primaria,
    );
  }

  void _abrirFiltroPopup({
    required String titulo,
    required List<Map<String, String>> opcoes,
    required String? selecionado,
    required ValueChanged<String?> onSelecionado,
    Color Function(String)? corBuilder,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _FiltroBottomSheet(
        titulo: titulo,
        opcoes: opcoes,
        selecionado: selecionado,
        onSelecionado: (id) {
          Navigator.pop(ctx);
          onSelecionado(id);
        },
        corBuilder: corBuilder,
      ),
    );
  }

  Widget _buildGraficoVolume(List<TreinoCompleto> dados) {
    if (dados.isEmpty) return const SizedBox(height: 120);

    final entries = dados.map((t) {
      double vol = 0;
      for (final ex in t.exercicios) {
        for (final s in ex.series) {
          vol += s.cargas * s.repeticoes;
        }
      }
      final dt = DateTime.tryParse(t.dataExecucao) ?? DateTime.now();
      return _BarEntry(label: '${dt.day}/${dt.month}', value: vol);
    }).toList();

    final maxY = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final maxYY = (maxY > 0 ? (maxY * 1.25) : 100).toDouble();

    return SizedBox(
      height: 210,
      child: Stack(
        children: [
          BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxYY,
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIdx, rod, rodIdx) {
                    return BarTooltipItem(
                      '${rod.toY.toStringAsFixed(0)} kg',
                      TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= entries.length) return const SizedBox();
                      if (entries.length > 10 && idx % 2 != 0) return const SizedBox();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(entries[idx].label, style: TextStyle(fontSize: 9, color: AppColors.textSecondary)),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) {
                      if (value == 0) return const SizedBox();
                      return Text('${(value / 1000).toStringAsFixed(0)}k', style: TextStyle(fontSize: 9, color: AppColors.textSecondary));
                    },
                  ),
                ),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(color: AppColors.textSecondary.withAlpha(25), strokeWidth: 1),
              ),
              barGroups: entries.asMap().entries.map((entry) {
                return BarChartGroupData(
                  x: entry.key,
                  barRods: [
                    BarChartRodData(
                      toY: entry.value.value,
                      color: AppColors.primaria,
                      width: entries.length > 15 ? 6 : 12,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: maxYY,
                        color: AppColors.textSecondary.withAlpha(15),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          Positioned.fill(
            child: LayoutBuilder(
              builder: (ctx, constraints) {
                const double leftReserved = 40;
                const double bottomReserved = 28;
                const double topReserved = 0;
                final double plotWidth = constraints.maxWidth - leftReserved;
                final double plotHeight = constraints.maxHeight - bottomReserved - topReserved;
                final int total = entries.length;
                final double spacePerBar = plotWidth / total;
                final double barW = total > 15 ? 6.0 : 12.0;

                return Stack(
                  children: entries.asMap().entries.map((e) {
                    final i = e.key;
                    final entry = e.value;
                    final barCenterX = leftReserved + (i + 0.5) * spacePerBar;
                    final barTopY = topReserved + plotHeight - (entry.value / maxYY) * plotHeight;
                    return Positioned(
                      left: barCenterX - 16,
                      top: barTopY - 16,
                      child: Text(
                        '${entry.value.toStringAsFixed(0)}kg',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaria,
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGraficoSeries(List<TreinoCompleto> dados) {
    if (dados.isEmpty) return const SizedBox(height: 120);

    final entries = dados.map((t) {
      int totalS = 0;
      for (final ex in t.exercicios) {
        totalS += ex.series.length;
      }
      final dt = DateTime.tryParse(t.dataExecucao) ?? DateTime.now();
      return _BarEntry(label: '${dt.day}/${dt.month}', value: totalS.toDouble());
    }).toList();

    final maxY = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final maxYY = maxY > 0 ? (maxY * 1.25) : 10.0;

    return SizedBox(
      height: 210,
      child: Stack(
        children: [
          BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxYY,
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIdx, rod, rodIdx) {
                    return BarTooltipItem(
                      '${rod.toY.toInt()} séries',
                      TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= entries.length) return const SizedBox();
                      if (entries.length > 10 && idx % 2 != 0) return const SizedBox();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(entries[idx].label, style: TextStyle(fontSize: 9, color: AppColors.textSecondary)),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) {
                      if (value == 0) return const SizedBox();
                      return Text('${value.toInt()}', style: TextStyle(fontSize: 9, color: AppColors.textSecondary));
                    },
                  ),
                ),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(color: AppColors.textSecondary.withAlpha(25), strokeWidth: 1),
              ),
              barGroups: entries.asMap().entries.map((entry) {
                return BarChartGroupData(
                  x: entry.key,
                  barRods: [
                    BarChartRodData(
                      toY: entry.value.value,
                      color: AppColors.sucesso,
                      width: entries.length > 15 ? 6 : 12,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: maxYY,
                        color: AppColors.textSecondary.withAlpha(15),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          Positioned.fill(
            child: LayoutBuilder(
              builder: (ctx, constraints) {
                const double leftReserved = 30;
                const double bottomReserved = 28;
                const double topReserved = 0;
                final double plotWidth = constraints.maxWidth - leftReserved;
                final double plotHeight = constraints.maxHeight - bottomReserved - topReserved;
                final int total = entries.length;
                final double spacePerBar = plotWidth / total;

                return Stack(
                  children: entries.asMap().entries.map((e) {
                    final i = e.key;
                    final entry = e.value;
                    final barCenterX = leftReserved + (i + 0.5) * spacePerBar;
                    final barTopY = topReserved + plotHeight - (entry.value / maxYY) * plotHeight;
                    return Positioned(
                      left: barCenterX - 8,
                      top: barTopY - 16,
                      child: Text(
                        '${entry.value.toInt()}',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: AppColors.sucesso,
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGraficoCarga(List<TreinoCompleto> dados, List<Exercicio> exercicios) {
    final filtroId = _exercicioFiltroId;

    if (filtroId != null) {
      return _buildGraficoCargaUnico(dados, exercicios, filtroId);
    }

    final exerciseIds = _topExercicios(dados, 5);
    if (exerciseIds.isEmpty) return const SizedBox(height: 120);

    final cores = [AppColors.primaria, AppColors.sucesso, AppColors.aviso, AppColors.erro, AppColors.gems];

    final List<LineChartBarData> lines = [];
    final legendaItems = <Widget>[];

    for (int i = 0; i < exerciseIds.length; i++) {
      final exId = exerciseIds[i];
      final nome = exercicios.where((e) => e.id == exId).map((e) => e.nome).firstOrNull ?? 'Ex. $exId';

      final pontos = <FlSpot>[];
      for (int j = 0; j < dados.length; j++) {
        final treino = dados[j];
        double maxCarga = 0;
        for (final ex in treino.exercicios) {
          if (ex.exercicioId != exId) continue;
          for (final s in ex.series) {
            if (s.cargas > maxCarga) maxCarga = s.cargas;
          }
        }
        if (maxCarga > 0) {
          pontos.add(FlSpot(j.toDouble(), maxCarga));
        }
      }

      if (pontos.isNotEmpty) {
        final cor = cores[i % cores.length];
        lines.add(LineChartBarData(
          spots: pontos,
          isCurved: true,
          color: cor,
          barWidth: 2.5,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) =>
                _ValorDotPainter(color: cor),
          ),
          belowBarData: BarAreaData(show: false),
        ));

        legendaItems.add(Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: cor, shape: BoxShape.circle)),
              const SizedBox(width: 4),
              Text(nome.length > 12 ? '${nome.substring(0, 12)}..' : nome,
                  style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
            ],
          ),
        ));
      }
    }

    if (lines.isEmpty) return const SizedBox(height: 120);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (legendaItems.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Wrap(children: legendaItems),
          ),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              minY: 0,
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= dados.length) return const SizedBox();
                      if (dados.length > 10 && idx % 2 != 0) return const SizedBox();
                      final dt = DateTime.tryParse(dados[idx].dataExecucao) ?? DateTime.now();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('${dt.day}/${dt.month}', style: TextStyle(fontSize: 9, color: AppColors.textSecondary)),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 35,
                    getTitlesWidget: (value, meta) {
                      if (value == 0) return const SizedBox();
                      return Text('${value.toInt()}', style: TextStyle(fontSize: 9, color: AppColors.textSecondary));
                    },
                  ),
                ),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(color: AppColors.textSecondary.withAlpha(25), strokeWidth: 1),
              ),
              lineBarsData: lines,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGraficoCargaUnico(List<TreinoCompleto> dados, List<Exercicio> exercicios, String exId) {
    final nome = exercicios.where((e) => e.id == exId).map((e) => e.nome).firstOrNull ?? exId;

    final pontos = <FlSpot>[];
    for (int j = 0; j < dados.length; j++) {
      final treino = dados[j];
      double maxCarga = 0;
      for (final ex in treino.exercicios) {
        if (ex.exercicioId != exId) continue;
        for (final s in ex.series) {
          if (s.cargas > maxCarga) maxCarga = s.cargas;
        }
      }
      if (maxCarga > 0) {
        pontos.add(FlSpot(j.toDouble(), maxCarga));
      }
    }

    if (pontos.isEmpty) {
      return Column(
        children: [
          Text(nome, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaria)),
          const SizedBox(height: 8),
          Center(
            child: Text('Nenhum registro de carga', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ),
        ],
      );
    }

    final maxY = pontos.map((p) => p.y).reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: AppColors.primaria, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(nome, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaria)),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: maxY > 0 ? (maxY * 1.15) : 100,
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= dados.length) return const SizedBox();
                      if (dados.length > 10 && idx % 2 != 0) return const SizedBox();
                      final dt = DateTime.tryParse(dados[idx].dataExecucao) ?? DateTime.now();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('${dt.day}/${dt.month}', style: TextStyle(fontSize: 9, color: AppColors.textSecondary)),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 35,
                    getTitlesWidget: (value, meta) {
                      if (value == 0) return const SizedBox();
                      return Text('${value.toInt()}', style: TextStyle(fontSize: 9, color: AppColors.textSecondary));
                    },
                  ),
                ),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(color: AppColors.textSecondary.withAlpha(25), strokeWidth: 1),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: pontos,
                  isCurved: true,
                  color: AppColors.primaria,
                  barWidth: 2.5,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) =>
                        _ValorDotPainter(color: AppColors.primaria),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppColors.primaria.withAlpha(25),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCargasMaximasGrupo(List<TreinoCompleto> dados, List<Exercicio> exercicios) {
    final grupo = _grupoMuscularFiltro;
    if (grupo == null) return const SizedBox.shrink();

    final cargasPorExercicio = <String, double>{};
    for (final t in dados) {
      for (final ex in t.exercicios) {
        final info = exercicios.where((e) => e.id == ex.exercicioId).firstOrNull;
        final musculo = info?.musculo ?? 'Outro';
        if (musculo != grupo) continue;
        for (final s in ex.series) {
          if (s.cargas > (cargasPorExercicio[ex.exercicioId] ?? 0)) {
            cargasPorExercicio[ex.exercicioId] = s.cargas;
          }
        }
      }
    }

    if (cargasPorExercicio.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Text('Nenhum exercício de carga para este grupo', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      );
    }

    final sorted = cargasPorExercicio.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final maxCarga = sorted.first.value;
    final cor = AppColors.muscleColors[grupo] ?? AppColors.primaria;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('CARGA MÁXIMA — $grupo', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1, color: cor)),
        const SizedBox(height: 10),
        ...sorted.map((entry) {
          final nome = exercicios.where((e) => e.id == entry.key).map((e) => e.nome).firstOrNull ?? entry.key;
          final pct = maxCarga > 0 ? entry.value / maxCarga : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(nome, style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    Text('${entry.value.toStringAsFixed(0)}kg', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: cor)),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 6,
                    backgroundColor: const Color(0xFF222233),
                    valueColor: AlwaysStoppedAnimation<Color>(cor),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  List<String> _topExercicios(List<TreinoCompleto> dados, int limit) {
    final contagem = <String, int>{};
    for (final t in dados) {
      for (final ex in t.exercicios) {
        contagem[ex.exercicioId] = (contagem[ex.exercicioId] ?? 0) + 1;
      }
    }
    final sorted = contagem.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(limit).map((e) => e.key).toList();
  }

  _ResumoGrafico _calcularResumo(List<TreinoCompleto> dados) {
    int totalSeries = 0;
    double totalVolume = 0;
    for (final t in dados) {
      for (final ex in t.exercicios) {
        totalSeries += ex.series.length;
        for (final s in ex.series) {
          totalVolume += s.cargas * s.repeticoes;
        }
      }
    }
    final treinosPorSemana = dados.isEmpty ? 0.0 : dados.length / (_dias / 7);
    return _ResumoGrafico(
      totalTreinos: dados.length,
      totalSeries: totalSeries,
      totalVolume: totalVolume,
      treinosPorSemana: treinosPorSemana,
    );
  }
}

class _FiltroBottomSheet extends StatefulWidget {
  final String titulo;
  final List<Map<String, String>> opcoes;
  final String? selecionado;
  final ValueChanged<String?> onSelecionado;
  final Color Function(String)? corBuilder;

  const _FiltroBottomSheet({
    required this.titulo,
    required this.opcoes,
    required this.selecionado,
    required this.onSelecionado,
    this.corBuilder,
  });

  @override
  State<_FiltroBottomSheet> createState() => _FiltroBottomSheetState();
}

class _FiltroBottomSheetState extends State<_FiltroBottomSheet> {
  final _controller = TextEditingController();
  String _busca = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtrados = _busca.isEmpty
        ? widget.opcoes
        : widget.opcoes.where((o) {
            final nome = (o['nome'] ?? '').toLowerCase();
            return nome.contains(_busca.toLowerCase());
          }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.85,
      expand: false,
      builder: (ctx, scrollController) => Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            decoration: BoxDecoration(
              color: Colors.grey[600],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.titulo,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                if (widget.selecionado != null)
                  TextButton(
                    onPressed: () => widget.onSelecionado(null),
                    child: Text('Limpar', style: TextStyle(color: AppColors.erro, fontSize: 13)),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _controller,
              autofocus: true,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Buscar ${widget.titulo.toLowerCase()}...',
                hintStyle: TextStyle(color: AppColors.textSecondary),
                prefixIcon: Icon(Icons.search, color: AppColors.textSecondary, size: 20),
                suffixIcon: _busca.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: AppColors.textSecondary, size: 18),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _busca = '');
                        },
                      )
                    : null,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                filled: true,
                fillColor: const Color(0xFF1E1E3A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => _busca = v),
            ),
          ),
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: [
                _buildItem(
                  nome: 'Todos',
                  isSelected: widget.selecionado == null,
                  onTap: () => widget.onSelecionado(null),
                ),
                if (filtrados.isEmpty && _busca.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text('Nenhum resultado para "$_busca"',
                          style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    ),
                  ),
                ...filtrados.map((o) => _buildItem(
                  nome: o['nome'] ?? o['id']!,
                  isSelected: widget.selecionado == o['id'],
                  cor: widget.corBuilder?.call(o['id']!),
                  onTap: () => widget.onSelecionado(o['id']),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem({
    required String nome,
    required bool isSelected,
    required VoidCallback onTap,
    Color? cor,
  }) {
    return ListTile(
      dense: true,
      leading: cor != null
          ? Container(width: 12, height: 12, decoration: BoxDecoration(color: cor, shape: BoxShape.circle))
          : null,
      title: Text(
        nome,
        style: TextStyle(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? (cor ?? AppColors.primaria) : AppColors.textPrimary,
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.check_circle, color: cor ?? AppColors.primaria, size: 20)
          : null,
      onTap: onTap,
    );
  }
}

class _BarEntry {
  final String label;
  final double value;
  const _BarEntry({required this.label, required this.value});
}

class _ResumoGrafico {
  final int totalTreinos;
  final int totalSeries;
  final double totalVolume;
  final double treinosPorSemana;
  const _ResumoGrafico({
    required this.totalTreinos,
    required this.totalSeries,
    required this.totalVolume,
    required this.treinosPorSemana,
  });
}

class _ValorDotPainter extends FlDotPainter {
  final Color _color;
  final double _radius;

  _ValorDotPainter({required Color color, double radius = 4})
      : _color = color,
        _radius = radius;

  @override
  Color get mainColor => _color;

  @override
  Size getSize(FlSpot spot) => Size(_radius * 2, _radius * 2 + 16);

  @override
  void draw(Canvas canvas, FlSpot spot, Offset offsetInCanvas) {
    final paint = Paint()..color = _color;
    canvas.drawCircle(offsetInCanvas, _radius, paint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: '${spot.y.toInt()}kg',
        style: TextStyle(
          color: _color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(offsetInCanvas.dx - textPainter.width / 2, offsetInCanvas.dy + _radius + 2),
    );
  }

  @override
  bool shouldRepaint(covariant _ValorDotPainter oldDelegate) =>
      oldDelegate._color != _color || oldDelegate._radius != _radius;

  @override
  FlDotPainter lerp(FlDotPainter a, FlDotPainter b, double t) => a;

  @override
  List<Object?> get props => [_color, _radius];
}

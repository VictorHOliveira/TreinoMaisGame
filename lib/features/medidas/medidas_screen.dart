import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/perfil.dart';
import 'package:treino_mais/providers/medidas_provider.dart';
import 'package:treino_mais/providers/missions_provider.dart';
import 'package:treino_mais/providers/theme_provider.dart';

enum _CampoMedida {
  peso('Peso', 'kg'),
  gorduraCorporal('% Gordura', '%'),
  cintura('Cintura', 'cm'),
  peito('Peitoral', 'cm'),
  bracoEsq('Braço Esq', 'cm'),
  bracoDir('Braço Dir', 'cm'),
  coxaEsq('Perna Esq', 'cm'),
  coxaDir('Perna Dir', 'cm');

  final String label;
  final String unidade;
  const _CampoMedida(this.label, this.unidade);
}

class MedidasScreen extends ConsumerStatefulWidget {
  const MedidasScreen({super.key});

  @override
  ConsumerState<MedidasScreen> createState() => _MedidasScreenState();
}

class _MedidasScreenState extends ConsumerState<MedidasScreen> {
  _CampoMedida _campoSelecionado = _CampoMedida.peso;

  @override
  Widget build(BuildContext context) {
    final medidas = ref.watch(medidasProvider);
    final notifier = ref.read(medidasProvider.notifier);
    final ordenadas = notifier.ordenadoPorData;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/perfil'),
        ),
        title: const Text('Medidas Corporais'),
        actions: [
          IconButton(
            icon: Icon(Icons.add_circle, color: AppColors.primaria, size: 30),
            onPressed: () => _abrirFormulario(context, ref),
          ),
        ],
      ),
      body: medidas.isEmpty
          ? _buildEmpty()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFiltroChips(),
                  const SizedBox(height: 16),
                  _buildGrafico(ordenadas),
                  const SizedBox(height: 24),
                  Text('HISTÓRICO',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
                  const SizedBox(height: 10),
                  ...ordenadas.reversed.map((m) => _MedidaCard(
                        medida: m,
                        anterior: ordenadas.length > 1 ? _anterior(ordenadas, m) : null,
                        onDelete: () => notifier.remover(m.id),
                      )),
                ],
              ),
            ),
    );
  }

  MedidaCorporal? _anterior(List<MedidaCorporal> ordenadas, MedidaCorporal atual) {
    final idx = ordenadas.indexOf(atual);
    return idx > 0 ? ordenadas[idx - 1] : null;
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.straighten, size: 64, color: Colors.grey[600]),
          const SizedBox(height: 12),
          Text('Nenhuma medida registrada', style: TextStyle(fontSize: 16, color: Colors.grey[500])),
          const SizedBox(height: 8),
          Text('Registre suas medidas para acompanhar o progresso',
              style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildFiltroChips() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _CampoMedida.values.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final campo = _CampoMedida.values[index];
          final ativo = _campoSelecionado == campo;
          return ChoiceChip(
            label: Text(campo.label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            selected: ativo,
            selectedColor: AppColors.primaria,
            backgroundColor: AppColors.card,
            labelStyle: TextStyle(color: ativo ? Colors.white : AppColors.textSecondary),
            side: BorderSide(color: ativo ? AppColors.primaria : AppColors.divider),
            onSelected: (_) => setState(() => _campoSelecionado = campo),
          );
        },
      ),
    );
  }

  Widget _buildGrafico(List<MedidaCorporal> ordenadas) {
    final dados = _extrairDados(ordenadas);

    if (dados.length < 1) {
      return Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Center(
          child: Text('Registre suas medidas para ver o gráfico',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[500])),
        ),
      );
    }

    final spots = <FlSpot>[];
    for (var i = 0; i < dados.length; i++) {
      spots.add(FlSpot(i.toDouble(), dados[i].$2));
    }

    final minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final padding = max((maxY - minY) * 0.15, maxY * 0.05);

    return Container(
      width: double.infinity,
      height: 220,
      padding: const EdgeInsets.fromLTRB(12, 20, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${_campoSelecionado.label} (${_campoSelecionado.unidade})',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Expanded(
            child: LineChart(
              LineChartData(
                minY: (minY - padding).clamp(0, minY),
                maxY: maxY + padding,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: ((maxY - minY) / 4).clamp(0.1, double.infinity),
                  getDrawingHorizontalLine: (value) => FlLine(color: AppColors.divider, strokeWidth: 0.5),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (value, meta) {
                        return Text(value.toStringAsFixed(0),
                            style: TextStyle(fontSize: 10, color: AppColors.textSecondary));
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= dados.length) return const SizedBox.shrink();
                        final d = DateTime.tryParse(dados[idx].$1);
                        if (d == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('${d.day}/${d.month}',
                              style: TextStyle(fontSize: 9, color: AppColors.textSecondary)),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    preventCurveOverShooting: true,
                    color: AppColors.primaria,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                        radius: 4,
                        color: AppColors.primaria,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primaria.withAlpha(30),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => AppColors.card,
                    tooltipBorder: BorderSide(color: AppColors.divider),
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final valor = spot.y.toStringAsFixed(1);
                        return LineTooltipItem(
                          '$valor ${_campoSelecionado.unidade}',
                          const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                        );
                      }).toList();
                    },
                  ),
                  handleBuiltInTouches: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<(String, double)> _extrairDados(List<MedidaCorporal> ordenadas) {
    final result = <(String, double)>[];
    for (final m in ordenadas) {
      final raw = _valorCampo(m);
      if (raw != null) {
        final val = double.tryParse(raw.replaceAll(',', '.'));
        if (val != null) result.add((m.data, val));
      }
    }
    return result;
  }

  String? _valorCampo(MedidaCorporal m) {
    switch (_campoSelecionado) {
      case _CampoMedida.peso:
        return m.peso;
      case _CampoMedida.gorduraCorporal:
        return m.gorduraCorporal;
      case _CampoMedida.cintura:
        return m.cintura;
      case _CampoMedida.peito:
        return m.peito;
      case _CampoMedida.bracoEsq:
        return m.bracoEsq ?? m.braco;
      case _CampoMedida.bracoDir:
        return m.bracoDir ?? m.braco;
      case _CampoMedida.coxaEsq:
        return m.coxaEsq ?? m.coxa;
      case _CampoMedida.coxaDir:
        return m.coxaDir ?? m.coxa;
    }
  }

  Future<void> _abrirFormulario(BuildContext context, WidgetRef ref) async {
    final pesoCtrl = TextEditingController();
    final gorduraCtrl = TextEditingController();
    final cinturaCtrl = TextEditingController();
    final peitoCtrl = TextEditingController();
    final bracoEsqCtrl = TextEditingController();
    final bracoDirCtrl = TextEditingController();
    final pernaEsqCtrl = TextEditingController();
    final pernaDirCtrl = TextEditingController();

    final resultado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Nova Medida'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(child: _field(pesoCtrl, 'Peso (kg)')),
                  const SizedBox(width: 8),
                  Expanded(child: _field(gorduraCtrl, '% Gordura')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _field(cinturaCtrl, 'Cintura (cm)')),
                  const SizedBox(width: 8),
                  Expanded(child: _field(peitoCtrl, 'Peitoral (cm)')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _field(bracoEsqCtrl, 'Braço Esq (cm)')),
                  const SizedBox(width: 8),
                  Expanded(child: _field(bracoDirCtrl, 'Braço Dir (cm)')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _field(pernaEsqCtrl, 'Perna Esq (cm)')),
                  const SizedBox(width: 8),
                  Expanded(child: _field(pernaDirCtrl, 'Perna Dir (cm)')),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              if (pesoCtrl.text.isNotEmpty || cinturaCtrl.text.isNotEmpty || peitoCtrl.text.isNotEmpty) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Salvar', style: TextStyle(color: AppColors.sucesso)),
          ),
        ],
      ),
    );

    if (resultado == true) {
      await ref.read(medidasProvider.notifier).adicionar(MedidaCorporal(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            data: DateTime.now().toIso8601String(),
            peso: pesoCtrl.text,
            cintura: cinturaCtrl.text,
            peito: peitoCtrl.text,
            gorduraCorporal: gorduraCtrl.text.isEmpty ? null : gorduraCtrl.text,
            bracoEsq: bracoEsqCtrl.text.isEmpty ? null : bracoEsqCtrl.text,
            bracoDir: bracoDirCtrl.text.isEmpty ? null : bracoDirCtrl.text,
            coxaEsq: pernaEsqCtrl.text.isEmpty ? null : pernaEsqCtrl.text,
            coxaDir: pernaDirCtrl.text.isEmpty ? null : pernaDirCtrl.text,
          ));
      if (ref.read(gamificacaoAtivaProvider)) {
        ref.read(missoesProvider.notifier).atualizarProgresso(medidaRegistradaHoje: true);
      }
    }
  }

  Widget _field(TextEditingController ctrl, String hint) {
    return TextField(
      controller: ctrl,
      keyboardType: TextInputType.number,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF555555), fontSize: 13),
        filled: true,
        fillColor: AppColors.fundo,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.divider)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.divider)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: AppColors.primaria)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        isDense: true,
      ),
    );
  }
}

class _MedidaCard extends StatelessWidget {
  final MedidaCorporal medida;
  final MedidaCorporal? anterior;
  final VoidCallback onDelete;

  const _MedidaCard({required this.medida, this.anterior, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final data = DateTime.tryParse(medida.data);
    final dataFmt = data != null ? DateFormat('dd/MM/yyyy').format(data) : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(dataFmt, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.erro, size: 18),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 20,
            runSpacing: 8,
            children: [
              if (medida.peso.isNotEmpty) _medidaItem('Peso', '${medida.peso} kg', _diff(medida.peso, anterior?.peso)),
              if (medida.gorduraCorporal != null)
                _medidaItem('% Gordura', '${medida.gorduraCorporal}%', _diff(medida.gorduraCorporal, anterior?.gorduraCorporal)),
              if (medida.cintura.isNotEmpty) _medidaItem('Cintura', '${medida.cintura} cm', _diff(medida.cintura, anterior?.cintura)),
              if (medida.peito.isNotEmpty) _medidaItem('Peitoral', '${medida.peito} cm', _diff(medida.peito, anterior?.peito)),
              if (medida.bracoEsq != null)
                _medidaItem('Braço Esq', '${medida.bracoEsq} cm', _diff(medida.bracoEsq, anterior?.bracoEsq)),
              if (medida.bracoDir != null)
                _medidaItem('Braço Dir', '${medida.bracoDir} cm', _diff(medida.bracoDir, anterior?.bracoDir)),
              if (medida.coxaEsq != null)
                _medidaItem('Perna Esq', '${medida.coxaEsq} cm', _diff(medida.coxaEsq, anterior?.coxaEsq)),
              if (medida.coxaDir != null)
                _medidaItem('Perna Dir', '${medida.coxaDir} cm', _diff(medida.coxaDir, anterior?.coxaDir)),
            ],
          ),
        ],
      ),
    );
  }

  String? _diff(String? atual, String? anterior) {
    if (atual == null || anterior == null) return null;
    final a = double.tryParse(atual);
    final b = double.tryParse(anterior);
    if (a == null || b == null) return null;
    final diff = a - b;
    if (diff == 0) return null;
    final prefix = diff > 0 ? '+' : '';
    return '$prefix${diff.toStringAsFixed(1)}';
  }

  Widget _medidaItem(String label, String valor, String? diff) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(valor, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            if (diff != null) ...[
              const SizedBox(width: 4),
              Text(diff,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: diff.startsWith('+') ? AppColors.sucesso : AppColors.erro)),
            ],
          ],
        ),
      ],
    );
  }
}

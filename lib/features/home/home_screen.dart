import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/app/router.dart';
import 'package:treino_mais/providers/gamification_provider.dart';
import 'package:treino_mais/providers/treinos_provider.dart';
import 'package:treino_mais/providers/medidas_provider.dart';
import 'package:treino_mais/providers/agua_provider.dart';
import 'package:treino_mais/providers/cardio_provider.dart';
import 'package:treino_mais/providers/theme_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/services/storage_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with RouteAware {
  Map<String, dynamic>? _treinoEmAndamento;
  Timer? _tempoTimer;
  int _tempoAndamento = 0;

  @override
  void initState() {
    super.initState();
    _carregarTreinoEmAndamento();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    rootNavObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    rootNavObserver.unsubscribe(this);
    _tempoTimer?.cancel();
    super.dispose();
  }

  @override
  void didPopNext() {
    _carregarTreinoEmAndamento();
  }

  void _carregarTreinoEmAndamento() {
    final dados = StorageService().get('treinos', 'em_andamento');
    if (dados != null && dados['treinoId'] != null) {
      final salvoEm = dados['salvoEm'] as String?;
      int tempo = dados['tempo'] as int? ?? 0;
      if (salvoEm != null) {
        final salvoDt = DateTime.tryParse(salvoEm);
        if (salvoDt != null) {
          tempo += DateTime.now().difference(salvoDt).inSeconds;
        }
      }
      setState(() {
        _treinoEmAndamento = dados;
        _tempoAndamento = tempo;
      });
      _tempoTimer?.cancel();
      _tempoTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _tempoAndamento++);
      });
    } else {
      _tempoTimer?.cancel();
      setState(() {
        _treinoEmAndamento = null;
        _tempoAndamento = 0;
      });
    }
  }

  String _formatarDuracao(int segundos) {
    final h = segundos ~/ 3600;
    final m = (segundos % 3600) ~/ 60;
    final s = segundos % 60;
    if (h > 0) return '${h}h${m.toString().padLeft(2, '0')}m';
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _obterMsgHorario() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Bom dia';
    if (h < 18) return 'Boa tarde';
    return 'Boa noite';
  }

  @override
  Widget build(BuildContext context) {
    final treinos = ref.watch(treinosProvider);
    final historico = ref.watch(historicoProvider);
    final personagem = ref.watch(gamificacaoProvider);
    final perfil = ref.watch(perfilProvider);
    final agua = ref.watch(aguaDiariaProvider);
    final cardio = ref.watch(cardioProvider);
    final gamificacaoAtiva = ref.watch(gamificacaoAtivaProvider);

    String nomeTreinoAndamento = '';
    int exerciciosConcluidos = 0;
    int totalExercicios = 0;
    if (_treinoEmAndamento != null) {
      final treinoId = _treinoEmAndamento!['treinoId'] as String;
      final treino = treinos.where((t) => t.id == treinoId).firstOrNull;
      nomeTreinoAndamento = treino?.nome ?? 'Treino';
      final exList = _treinoEmAndamento!['exercicios'] as List? ?? [];
      totalExercicios = exList.length;
      exerciciosConcluidos = exList.where((ex) {
        final series = ex['series'] as List? ?? [];
        return series.any((s) => s['concluida'] == true);
      }).length;
    }

    return Scaffold(
      appBar: AppBar(
        leading: gamificacaoAtiva
            ? Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              )
            : null,
        title: const Text('Treino Mais'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => context.push('/perfil'),
          ),
        ],
      ),
      drawer: gamificacaoAtiva
          ? Drawer(
              backgroundColor: AppColors.fundo,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(_obterMsgHorario(), style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(perfil.nome.isNotEmpty ? perfil.nome : 'Atleta', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 24),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    _drawerItem(Icons.trending_up, 'Progressão', () { Navigator.pop(context); context.push('/progressao'); }),
                    _drawerItem(Icons.star, 'Missões', () { Navigator.pop(context); context.push('/missoes'); }),
                    _drawerItem(Icons.store, 'Loja', () { Navigator.pop(context); context.push('/loja'); }),
                    _drawerItem(Icons.sports_martial_arts, 'Batalha', () { Navigator.pop(context); context.push('/batalha'); }),
                    _drawerItem(Icons.map, 'Mapa', () { Navigator.pop(context); context.push('/mapa'); }),
                  ],
                ),
              ),
            )
          : null,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_obterMsgHorario()}, ${perfil.nome.isNotEmpty ? perfil.nome : 'Atleta'}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                if (gamificacaoAtiva) ...[
                  _buildGamificationBar(personagem),
                  const SizedBox(height: 16),
                  _buildCard(
                    context,
                    title: 'Progresso',
                    icon: Icons.star,
                    color: AppColors.ouro,
                    child: Column(
                      children: [
                        _StatRow(label: 'Nível', value: '${personagem.nivel}'),
                        _StatRow(label: 'XP', value: '${personagem.xp} / ${personagem.xpProximoNivel}'),
                        _StatRow(label: 'Moedas', value: '${personagem.moedas}'),
                        _StatRow(label: 'Sequência', value: '${personagem.streak} dias'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    _buildStatTile(context, Icons.fitness_center, '${treinos.length}', 'Treinos', () => context.push('/treinos')),
                    const SizedBox(width: 12),
                    _buildStatTile(context, Icons.check_circle, '${historico.length}', 'Concluídos', () => context.push('/concluidos')),
                    const SizedBox(width: 12),
                    _buildStatTile(context, Icons.bar_chart, '${historico.length}', 'Gráficos', () => context.push('/graficos')),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildStatTile(context, Icons.water_drop, '${agua.totalMl}ml', 'Água', () => context.push('/agua')),
                    const SizedBox(width: 12),
                    _buildStatTile(context, Icons.favorite, '${cardio.length}', 'Cardio', () => context.push('/cardio')),
                    const SizedBox(width: 12),
                    _buildStatTile(context, Icons.share, '-', 'Compartilhar', () => context.push('/compartilhar')),
                  ],
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => context.push('/iniciar-treino'),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.primaria,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.play_circle, color: Colors.white, size: 32),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Iniciar Treino', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                              SizedBox(height: 2),
                              Text('Escolha um treino para começar agora', style: TextStyle(fontSize: 13, color: Colors.white70)),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: Colors.white.withAlpha(180), size: 24),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildSecaoGrafico('RECORD DE PESO', _buildGraficoRecordPeso(historico)),
                const SizedBox(height: 24),
              ],
            ),
          ),
          if (_treinoEmAndamento != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildPainelFlutuante(
                nomeTreinoAndamento,
                exerciciosConcluidos,
                totalExercicios,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGamificationBar(dynamic p) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _gamStat('🔥', '${p.streak}', AppColors.streak, () {}),
          _gamStat('⭐', 'Nv.${p.nivel}', AppColors.ouro, () => context.push('/progressao')),
          _gamStat('🪙', '${p.moedas}', AppColors.ouro, () => context.push('/loja')),
          _gamStat('💎', '${p.gems}', AppColors.gems, () => context.push('/loja')),
        ],
      ),
    );
  }

  Widget _gamStat(String emoji, String valor, Color cor, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 4),
          Text(valor, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: cor)),
        ],
      ),
    );
  }

  Widget _buildQuickLink(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaria, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold))),
            Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile(BuildContext context, IconData icon, String numero, String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primaria, size: 26),
              const SizedBox(height: 6),
              Text(numero, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPainelFlutuante(String nome, int concluidos, int total) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: GestureDetector(
        onTap: () => context.push('/executar-treino/${_treinoEmAndamento!['treinoId']}'),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.aviso.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.timer, color: AppColors.aviso, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Treino em Andamento', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  Text('$nome • $concluidos/$total exercícios', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Text(_formatarDuracao(_tempoAndamento), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.aviso)),
            const SizedBox(width: 8),
            Icon(Icons.play_arrow, color: AppColors.textPrimary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSecaoGrafico(String titulo, Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildGraficoRecordPeso(List<TreinoCompleto> historico) {
    final sorted = List<TreinoCompleto>.from(historico)
      ..sort((a, b) => a.dataExecucao.compareTo(b.dataExecucao));
    final ultimos = sorted.length > 7 ? sorted.sublist(sorted.length - 7) : sorted;
    if (ultimos.isEmpty) {
      return SizedBox(
        height: 120,
        child: Center(
          child: Text('Complete treinos para ver seu progresso',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ),
      );
    }

    final entries = ultimos.map((t) {
      double maxCarga = 0;
      for (final ex in t.exercicios) {
        for (final s in ex.series) {
          if (s.cargas > maxCarga) maxCarga = s.cargas;
        }
      }
      final dt = DateTime.tryParse(t.dataExecucao) ?? DateTime.now();
      return _BarEntry('${dt.day}/${dt.month}', maxCarga);
    }).toList();

    final maxY = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final maxYY = (maxY > 0 ? (maxY * 1.25) : 100).toDouble();

    return SizedBox(
      height: 180,
      child: BarChart(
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
                reservedSize: 36,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox();
                  return Text('${value.toStringAsFixed(0)}', style: TextStyle(fontSize: 9, color: AppColors.textSecondary));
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
                  width: entries.length > 5 ? 10 : 14,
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
    );
  }

  Widget _buildCard(BuildContext context,
      {required String title,
      required IconData icon,
      required Color color,
      required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.primaria, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaria, size: 22),
      title: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }
}

class _BarEntry {
  final String label;
  final double value;
  const _BarEntry(this.label, this.value);
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

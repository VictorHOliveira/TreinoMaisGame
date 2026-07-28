import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/providers/agua_provider.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/widgets/calendar_widget.dart';

class AguaHistoricoScreen extends ConsumerStatefulWidget {
  const AguaHistoricoScreen({super.key});

  @override
  ConsumerState<AguaHistoricoScreen> createState() => _AguaHistoricoScreenState();
}

class _AguaHistoricoScreenState extends ConsumerState<AguaHistoricoScreen> {
  String? _diaSelecionado;

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(aguaConfigProvider);
    final notifier = ref.read(aguaDiariaProvider.notifier);
    final historico = StorageService().getAguaHistorico();

    final hoje = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final coposHoje = notifier.totalCopos;

    final datasComAgua = <String>{...historico.keys};
    if (coposHoje > 0) {
      datasComAgua.add(hoje);
    }

    final metaMl = config.metaDiaria;
    final copoMl = config.copoMl;
    final metaCopo = metaMl > 0 && copoMl > 0 ? (metaMl / copoMl).ceil() : 8;

    int coposDia = 0;
    if (_diaSelecionado != null) {
      if (_diaSelecionado == hoje) {
        coposDia = coposHoje;
      } else {
        coposDia = historico[_diaSelecionado] ?? 0;
      }
    }

    final mlDia = coposDia * copoMl;
    final progresso = metaCopo > 0 ? (coposDia / metaCopo).clamp(0.0, 1.0) : 0.0;
    final metaAtingida = coposDia >= metaCopo;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/agua'),
        ),
        title: const Text('Histórico de Hidratação'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CalendarWidget(
              datasComAtividade: datasComAgua,
              dotColor: Colors.blue,
              selectedDay: _diaSelecionado,
              onDayTap: (dataStr) {
                setState(() {
                  if (_diaSelecionado == dataStr) {
                    _diaSelecionado = null;
                  } else {
                    _diaSelecionado = dataStr;
                  }
                });
              },
            ),
            if (_diaSelecionado != null && coposDia > 0) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(
                    metaAtingida ? Icons.check_circle : Icons.water_drop,
                    color: metaAtingida ? AppColors.sucesso : Colors.blue,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_formatarData(_diaSelecionado!),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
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
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _infoStat('Copos', '$coposDia'),
                        _infoStat('Total', '$mlDia ml'),
                        _infoStat('Meta', '${config.metaDiaria} ml'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progresso,
                        minHeight: 8,
                        backgroundColor: AppColors.divider,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          metaAtingida ? AppColors.sucesso : Colors.blue,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      metaAtingida ? 'Meta atingida!' : '$coposDia de $metaCopo copos',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: metaAtingida ? AppColors.sucesso : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (_diaSelecionado != null && coposDia == 0) ...[
              const SizedBox(height: 20),
              Center(
                child: Text('Nenhum registro de hidratação neste dia',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatarData(String dataStr) {
    final data = DateTime.tryParse(dataStr);
    if (data == null) return dataStr;
    return DateFormat("EEEE, dd 'de' MMMM", 'pt_BR').format(data);
  }

  Widget _infoStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}

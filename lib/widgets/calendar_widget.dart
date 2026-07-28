import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:treino_mais/app/theme.dart';

const _nomesMeses = [
  'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
  'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
];
const _diasSemana = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];

class CalendarWidget extends StatefulWidget {
  final Set<String> datasComAtividade;
  final void Function(String dataStr)? onDayTap;
  final Color dotColor;
  final String? selectedDay;

  const CalendarWidget({
    super.key,
    required this.datasComAtividade,
    this.onDayTap,
    this.dotColor = AppColors.sucesso,
    this.selectedDay,
  });

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  late int _ano;
  late int _mes;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _ano = now.year;
    _mes = now.month;
  }

  @override
  Widget build(BuildContext context) {
    final hojeStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final diasNoMes = DateTime(_ano, _mes + 1, 0).day;
    final primeiroDiaSemana = DateTime(_ano, _mes, 1).weekday % 7;

    final celulas = <int?>[];
    for (var i = 0; i < primeiroDiaSemana; i++) celulas.add(null);
    for (var d = 1; d <= diasNoMes; d++) celulas.add(d);

    final linhas = <List<int?>>[];
    for (var i = 0; i < celulas.length; i += 7) {
      final row = celulas.sublist(i, (i + 7).clamp(0, celulas.length));
      while (row.length < 7) row.add(null);
      linhas.add(row);
    }

    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => setState(() {
                  _mes--;
                  if (_mes < 1) { _mes = 12; _ano--; }
                }),
                icon: Icon(Icons.chevron_left, color: AppColors.textPrimary),
              ),
              Text('${_nomesMeses[_mes - 1]} $_ano',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: () => setState(() {
                  _mes++;
                  if (_mes > 12) { _mes = 1; _ano++; }
                }),
                icon: Icon(Icons.chevron_right, color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: _diasSemana.take(7).map((d) => Expanded(
              child: Center(
                child: Text(d, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              ),
            )).toList(),
          ),
          const SizedBox(height: 8),
          ...linhas.map((linha) => Row(
            children: linha.map((dia) {
              if (dia == null) return const Expanded(child: SizedBox(height: 44));
              final diaStr = '$_ano-${_mes.toString().padLeft(2, '0')}-${dia.toString().padLeft(2, '0')}';
              final temAtividade = widget.datasComAtividade.contains(diaStr);
              final ehHoje = diaStr == hojeStr;

              return Expanded(
                child: GestureDetector(
                  onTap: temAtividade && widget.onDayTap != null ? () => widget.onDayTap!(diaStr) : null,
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: ehHoje ? AppColors.primaria : null,
                            shape: BoxShape.circle,
                            border: diaStr == widget.selectedDay
                                ? Border.all(color: AppColors.sucesso, width: 2)
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: Text('$dia', style: TextStyle(
                            fontSize: 14,
                            fontWeight: ehHoje ? FontWeight.bold : FontWeight.normal,
                            color: AppColors.textPrimary,
                          )),
                        ),
                        if (temAtividade)
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(color: widget.dotColor, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          )),
        ],
      ),
    );
  }
}

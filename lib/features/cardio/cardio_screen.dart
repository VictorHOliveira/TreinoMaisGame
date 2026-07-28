import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/perfil.dart';
import 'package:treino_mais/providers/cardio_provider.dart';
import 'package:treino_mais/providers/missions_provider.dart';
import 'package:treino_mais/providers/theme_provider.dart';
import 'package:treino_mais/widgets/calendar_widget.dart';

class CardioScreen extends ConsumerStatefulWidget {
  const CardioScreen({super.key});

  @override
  ConsumerState<CardioScreen> createState() => _CardioScreenState();
}

class _CardioScreenState extends ConsumerState<CardioScreen> {
  bool _showCalendar = false;

  @override
  Widget build(BuildContext context) {
    final cardio = ref.watch(cardioProvider);
    final notifier = ref.read(cardioProvider.notifier);
    final minutosHoje = notifier.minutosHoje();
    final minutosSemana = notifier.minutosSemana();
    final datasComCardio = cardio.map((e) => e.data).toSet();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && context.mounted) context.go('/');
      },
      child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Cardio'),
        actions: [
          IconButton(
            icon: Icon(
              _showCalendar ? Icons.list : Icons.calendar_month,
              color: AppColors.textSecondary,
              size: 24,
            ),
            onPressed: () => setState(() => _showCalendar = !_showCalendar),
          ),
          IconButton(
            icon: Icon(Icons.add_circle, color: AppColors.primaria, size: 30),
            onPressed: () => context.push('/adicionar-cardio'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                _statMini(Icons.today, '${minutosHoje}min', 'Hoje'),
                const SizedBox(width: 8),
                _statMini(Icons.date_range, '${minutosSemana}min', 'Semana'),
                const SizedBox(width: 8),
                _statMini(Icons.favorite, '${cardio.length}', 'Registros'),
              ],
            ),
          ),
          Expanded(
            child: _showCalendar
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: CalendarWidget(
                      datasComAtividade: datasComCardio,
                      dotColor: AppColors.erro,
                      onDayTap: (dataStr) => _mostrarDetalhes(dataStr, cardio),
                    ),
                  )
                : cardio.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.favorite, size: 64, color: Colors.grey[600]),
                            const SizedBox(height: 12),
                            Text('Nenhum registro', style: TextStyle(fontSize: 16, color: Colors.grey[500])),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: cardio.length,
                        itemBuilder: (context, index) {
                          final entry = cardio[cardio.length - 1 - index];
                          return _CardioCard(
                            entry: entry,
                            onDelete: () {
                              notifier.remover(entry.id);
                              if (ref.read(gamificacaoAtivaProvider)) {
                                ref.read(missoesProvider.notifier).atualizarProgresso();
                              }
                            },
                          );
                        },
                                             ),
          ),
        ],
      ),
      ),
    );
  }

  void _mostrarDetalhes(String dataStr, List<CardioEntry> cardio) {
    final registros = cardio.where((e) => e.data == dataStr).toList();
    if (registros.isEmpty) return;

    final data = DateTime.tryParse(dataStr);
    final dataFmt = data != null
        ? DateFormat("EEEE, dd 'de' MMMM", 'pt_BR').format(data)
        : dataStr;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.6),
        decoration: BoxDecoration(
          color: AppColors.fundo,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: const Color(0xFF555555), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.favorite, color: AppColors.erro, size: 28),
                const SizedBox(width: 10),
                Expanded(child: Text(dataFmt, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(color: AppColors.card, shape: BoxShape.circle),
                    child: const Icon(Icons.close, size: 20, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...registros.map((entry) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.erro.withAlpha(30),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.favorite, color: AppColors.erro, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.tipo.name[0].toUpperCase() + entry.tipo.name.substring(1),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        Text('${entry.duracaoMinutos}min${entry.calorias > 0 ? ' • ${entry.calorias} cal' : ''}',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _statMini(IconData icon, String valor, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: AppColors.erro),
            const SizedBox(height: 4),
            Text(valor, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _CardioCard extends StatelessWidget {
  final CardioEntry entry;
  final VoidCallback onDelete;

  const _CardioCard({required this.entry, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: AppColors.erro.withAlpha(30),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.favorite, color: AppColors.erro, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.tipo.name[0].toUpperCase() + entry.tipo.name.substring(1),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Text('${entry.duracaoMinutos}min${entry.calorias > 0 ? ' • ${entry.calorias} cal' : ''}',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.erro, size: 20),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

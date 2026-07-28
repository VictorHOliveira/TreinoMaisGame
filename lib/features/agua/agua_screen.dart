import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/providers/agua_provider.dart';
import 'package:treino_mais/providers/missions_provider.dart';
import 'package:treino_mais/providers/theme_provider.dart';

class AguaScreen extends ConsumerWidget {
  const AguaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agua = ref.watch(aguaDiariaProvider);
    final config = ref.watch(aguaConfigProvider);
    final notifier = ref.read(aguaDiariaProvider.notifier);
    final metaMl = config.metaDiaria;
    final progresso = metaMl > 0 ? (notifier.totalMl / metaMl).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Hidratação'),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_month, color: AppColors.textSecondary, size: 24),
            onPressed: () => context.push('/agua-historico'),
          ),
          IconButton(
            icon: Icon(Icons.settings, color: AppColors.textSecondary, size: 24),
            onPressed: () => context.push('/agua-config'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            SizedBox(
              width: 180,
              height: 180,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progresso,
                    strokeWidth: 12,
                    backgroundColor: AppColors.card,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.water_drop, color: Colors.blue, size: 32),
                        const SizedBox(height: 4),
                        Text('${notifier.totalMl}',
                            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                        Text('de $metaMl ml',
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                ref.read(aguaDiariaProvider.notifier).adicionarCopo(config.copoMl);
                if (ref.read(gamificacaoAtivaProvider)) {
                  ref.read(missoesProvider.notifier).atualizarProgresso();
                }
              },
              child: Container(
                width: 200,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.water_drop, color: Colors.white, size: 28),
                    const SizedBox(height: 6),
                    Text('Tomei! ${config.copoMl}ml',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('${notifier.totalCopos} copos registrados hoje',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            if (agua.copos.isNotEmpty) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text('REGISTROS',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
              ),
              const SizedBox(height: 8),
              ...agua.copos.reversed.map((copo) {
                final hora = DateTime.tryParse(copo.timestamp);
                final horaFmt = hora != null ? '${hora.hour.toString().padLeft(2, '0')}:${hora.minute.toString().padLeft(2, '0')}' : '';
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.water_drop, color: Colors.blue, size: 18),
                      const SizedBox(width: 10),
                      Text('${copo.ml} ml',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      const Spacer(),
                      Text(horaFmt,
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/perfil.dart';
import 'package:treino_mais/providers/agua_provider.dart';
import 'package:treino_mais/services/notification_service.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';

class AguaConfigScreen extends ConsumerStatefulWidget {
  const AguaConfigScreen({super.key});

  @override
  ConsumerState<AguaConfigScreen> createState() => _AguaConfigScreenState();
}

class _AguaConfigScreenState extends ConsumerState<AguaConfigScreen> {
  late bool _notifAtivada;
  late TextEditingController _intervaloCtrl;
  late TextEditingController _copoCtrl;
  late TextEditingController _metaCtrl;

  @override
  void initState() {
    super.initState();
    final config = ref.read(aguaConfigProvider);
    _notifAtivada = config.notificacaoAtivada;
    _intervaloCtrl = TextEditingController(text: config.intervaloMinutos.toString());
    _copoCtrl = TextEditingController(text: config.copoMl.toString());
    _metaCtrl = TextEditingController(text: config.metaDiaria.toString());
  }

  @override
  void dispose() {
    _intervaloCtrl.dispose();
    _copoCtrl.dispose();
    _metaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final metaResumo = (int.tryParse(_metaCtrl.text) ?? 0) * (int.tryParse(_copoCtrl.text) ?? 250);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/agua'),
        ),
        title: const Text('Configurações de Água'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Configure seus lembretes e metas de hidratação.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            _buildCard(
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.notifications, color: AppColors.primaria, size: 20),
                      const SizedBox(width: 10),
                      const Text('Notificações',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Switch(
                    value: _notifAtivada,
                    onChanged: (v) => setState(() => _notifAtivada = v),
                    activeThumbColor: AppColors.primaria,
                  ),
                ],
              ),
              subtitle: 'Receba lembretes periódicos para beber água',
            ),
            const SizedBox(height: 12),
            _buildCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('INTERVALO ENTRE LEMBRETES (minutos)',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _intervaloCtrl,
                    keyboardType: TextInputType.number,
                    enabled: _notifAtivada,
                    style: const TextStyle(fontSize: 16),
                    decoration: _inputDecoration('60'),
                  ),
                ],
              ),
              subtitle: 'A cada quantos minutos você quer ser lembrado?',
            ),
            const SizedBox(height: 12),
            _buildCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('TAMANHO DO COPO (ml)',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _copoCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 16),
                    decoration: _inputDecoration('250'),
                  ),
                ],
              ),
              subtitle: 'Quantos ml tem seu copo ou garrafa?',
            ),
            const SizedBox(height: 12),
            _buildCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('META DIÁRIA (copos)',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _metaCtrl,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 16),
                    decoration: _inputDecoration('8'),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
              subtitle: 'Quantos copos você quer tomar por dia?',
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.water_drop, color: Colors.blue, size: 18),
                  const SizedBox(width: 8),
                  Text('Meta: ${metaResumo}ml/dia',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 20),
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

  Widget _buildCard(Widget child, {String? subtitle}) {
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
          child,
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(subtitle, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF555555)),
      filled: true,
      fillColor: AppColors.fundo,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.divider)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.divider)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.primaria)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Future<void> _salvar() async {
    final intervalo = int.tryParse(_intervaloCtrl.text);
    final copoMl = int.tryParse(_copoCtrl.text);
    final metaDiaria = int.tryParse(_metaCtrl.text);

    if (intervalo == null || intervalo < 1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Intervalo deve ser no mínimo 1 minuto')));
      return;
    }
    if (copoMl == null || copoMl < 50) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tamanho do copo deve ser no mínimo 50ml')));
      return;
    }
    if (metaDiaria == null || metaDiaria < 1) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Meta diária deve ser no mínimo 1 copo')));
      return;
    }

    final config = ConfigAgua(
      notificacaoAtivada: _notifAtivada,
      intervaloMinutos: intervalo,
      copoMl: copoMl,
      metaDiaria: metaDiaria,
    );

    ref.read(aguaConfigProvider.notifier).state = config;
    await StorageService().saveAguaConfig(config.toJson());
    CloudSync().saveAguaConfig(config.toJson());

    final notifService = NotificationService();
    await notifService.init();

    if (_notifAtivada) {
      final permitido = await notifService.pedirPermissao();
      if (permitido) {
        await notifService.agendarLembreteRegular(intervalo);
      }
    } else {
      await notifService.cancelarTodos();
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_notifAtivada ? 'Configurações salvas com notificações!' : 'Configurações salvas!')),
      );
      context.go('/agua');
    }
  }
}

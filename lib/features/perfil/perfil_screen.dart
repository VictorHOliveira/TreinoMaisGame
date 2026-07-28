import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/perfil.dart';
import 'package:treino_mais/providers/medidas_provider.dart';
import 'package:treino_mais/providers/theme_provider.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';

const _niveis = [
  (valor: 'iniciante', label: 'Iniciante', icon: Icons.eco),
  (valor: 'intermediario', label: 'Intermediário', icon: Icons.local_fire_department),
  (valor: 'avancado', label: 'Avançado', icon: Icons.emoji_events),
];

const _objetivos = ['Hipertrofia', 'Perda de peso', 'Força', 'Resistência', 'Saúde geral'];
const _diasSemana = ['1', '2', '3', '4', '5', '6', '7'];

class PerfilScreen extends ConsumerStatefulWidget {
  const PerfilScreen({super.key});

  @override
  ConsumerState<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends ConsumerState<PerfilScreen> {
  late TextEditingController _nomeCtrl;
  late TextEditingController _idadeCtrl;
  late TextEditingController _alturaCtrl;
  bool _salvou = false;

  @override
  void initState() {
    super.initState();
    final perfil = ref.read(perfilProvider);
    _nomeCtrl = TextEditingController(text: perfil.nome);
    _idadeCtrl = TextEditingController(text: perfil.idade);
    _alturaCtrl = TextEditingController(text: perfil.altura);
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _idadeCtrl.dispose();
    _alturaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final perfil = ref.watch(perfilProvider);
    ref.watch(currentThemeProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Meu Perfil'),
        actions: [
          IconButton(
            icon: Icon(Icons.settings, color: AppColors.textSecondary, size: 24),
            onPressed: () => context.push('/configuracoes'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAvatar(perfil),
            const SizedBox(height: 24),
            _buildLabel('NOME'),
            _buildTextField(_nomeCtrl, 'Seu nome'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('IDADE'),
                      _buildTextField(_idadeCtrl, 'Ex: 25', isNumber: true),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('ALTURA (cm)'),
                      _buildTextField(_alturaCtrl, 'Ex: 175', isNumber: true),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildLabel('NÍVEL DE TREINO'),
            _buildNiveis(perfil),
            const SizedBox(height: 20),
            _buildLabel('OBJETIVO'),
            _buildObjetivos(perfil),
            const SizedBox(height: 20),
            _buildLabel('DIAS POR SEMANA'),
            _buildDias(perfil),
            const SizedBox(height: 24),
            _buildSalvarBtn(perfil),
            const SizedBox(height: 16),
            _buildMedidasBtn(),
            const SizedBox(height: 24),
            _buildLimparBtn(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(PerfilUsuario perfil) {
    final inicial = perfil.nome.trim().isNotEmpty ? perfil.nome.trim()[0].toUpperCase() : '?';
    final hasFoto = perfil.fotoUri != null && perfil.fotoUri!.isNotEmpty;

    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _selecionarFoto,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.primaria,
                  backgroundImage: hasFoto ? MemoryImage(base64Decode(perfil.fotoUri!)) : null,
                  child: hasFoto
                      ? null
                      : Text(inicial, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primaria,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.fundo, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text('Toque na foto para alterar', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, {bool isNumber = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF555555)),
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.divider)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.divider)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.primaria)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildNiveis(PerfilUsuario perfil) {
    return Row(
      children: _niveis.map((n) {
        final ativo = perfil.nivel == n.valor;
        return Expanded(
          child: GestureDetector(
            onTap: () => ref.read(perfilProvider.notifier).atualizar(perfil.copyWith(nivel: n.valor)),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: ativo ? AppColors.primaria : AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ativo ? AppColors.primaria : AppColors.divider),
              ),
              child: Column(
                children: [
                  Icon(n.icon, size: 22, color: ativo ? Colors.white : AppColors.textSecondary),
                  const SizedBox(height: 4),
                  Text(n.label,
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600, color: ativo ? Colors.white : AppColors.textSecondary)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildObjetivos(PerfilUsuario perfil) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _objetivos.map((obj) {
        final ativo = perfil.objetivo.contains(obj);
        return GestureDetector(
          onTap: () {
            final novo = ativo
                ? perfil.objetivo.where((o) => o != obj).toList()
                : [...perfil.objetivo, obj];
            ref.read(perfilProvider.notifier).atualizar(perfil.copyWith(objetivo: novo));
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: ativo ? AppColors.primaria : AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: ativo ? AppColors.primaria : AppColors.divider),
            ),
            child: Text(obj,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600, color: ativo ? Colors.white : AppColors.textSecondary)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDias(PerfilUsuario perfil) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _diasSemana.map((d) {
        final ativo = perfil.diasPorSemana == d;
        return GestureDetector(
          onTap: () => ref.read(perfilProvider.notifier).atualizar(perfil.copyWith(diasPorSemana: d)),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: ativo ? AppColors.primaria : AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ativo ? AppColors.primaria : AppColors.divider),
            ),
            child: Center(
              child: Text('${d}x',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ativo ? Colors.white : AppColors.textSecondary)),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSalvarBtn(PerfilUsuario perfil) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () async {
          if (_nomeCtrl.text.trim().isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Digite seu nome')));
            return;
          }
          await ref.read(perfilProvider.notifier).atualizar(perfil.copyWith(
                nome: _nomeCtrl.text.trim(),
                idade: _idadeCtrl.text.trim(),
                altura: _alturaCtrl.text.trim(),
              ));
          setState(() => _salvou = true);
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) setState(() => _salvou = false);
          });
        },
        icon: Icon(_salvou ? Icons.check_circle : Icons.save_outlined, size: 22),
        label: Text(_salvou ? 'Salvo!' : 'Salvar Perfil'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.sucesso,
          padding: const EdgeInsets.all(18),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildMedidasBtn() {
    return GestureDetector(
      onTap: () => context.push('/medidas'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Icon(Icons.straighten, color: AppColors.primaria, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Medidas Corporais',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text('Acompanhe peso, cintura, braço e mais',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildLimparBtn() {
    return GestureDetector(
      onTap: _confirmarLimparDados,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF6B1111).withAlpha(30),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.erro.withAlpha(80)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_outline, color: AppColors.erro, size: 20),
            SizedBox(width: 8),
            Text('Limpar Todos os Dados',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.erro)),
          ],
        ),
      ),
    );
  }

  Future<void> _selecionarFoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, maxWidth: 256, maxHeight: 256, imageQuality: 30);
    if (image != null) {
      final bytes = await image.readAsBytes();
      final base64Str = base64Encode(bytes);
      final perfil = ref.read(perfilProvider);
      await ref.read(perfilProvider.notifier).atualizar(perfil.copyWith(fotoUri: base64Str));
    }
  }

  void _confirmarLimparDados() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Atenção'),
        content: const Text(
            'Isso vai apagar TODOS os seus dados: treinos, histórico, medidas, cardios, água e exercícios personalizados. Essa ação não pode ser desfeita.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              showDialog(
                context: context,
                builder: (ctx2) => AlertDialog(
                  backgroundColor: AppColors.card,
                  title: const Text('Confirmação Final'),
                  content: const Text('Tem certeza absoluta? Todos os dados serão perdidos permanentemente.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx2), child: const Text('Cancelar')),
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(ctx2);
                        try {
                          await StorageService().limparTudo();
                          await CloudSync().clearAll();
                          if (mounted) context.go('/login');
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Não foi possível apagar os dados')));
                          }
                        }
                      },
                      child: const Text('Sim, Apagar', style: TextStyle(color: AppColors.erro)),
                    ),
                  ],
                ),
              );
            },
            child: const Text('Apagar Tudo', style: TextStyle(color: AppColors.erro)),
          ),
        ],
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:treino_mais/models/missions.dart';
import 'package:treino_mais/engine/missions_engine.dart' as eng;
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';
import 'package:treino_mais/providers/gamification_provider.dart';
import 'package:treino_mais/providers/cardio_provider.dart';
import 'package:treino_mais/providers/agua_provider.dart';
import 'package:treino_mais/providers/treinos_provider.dart';

final missoesProvider = StateNotifierProvider<MissoesNotifier, EstadoMissoes>((ref) {
  return MissoesNotifier(ref);
});

class MissoesNotifier extends StateNotifier<EstadoMissoes> {
  final Ref _ref;
  Timer? _midnightTimer;

  MissoesNotifier(this._ref) : super(const EstadoMissoes()) {
    _carregar();
    _agendarProximoReset();
  }

  void _agendarProximoReset() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final proximaMeiaNoite = DateTime(now.year, now.month, now.day + 1);
    final ateMeiaNoite = proximaMeiaNoite.difference(now);
    _midnightTimer = Timer(ateMeiaNoite, _onMeiaNoite);
  }

  void _onMeiaNoite() {
    if (!mounted) return;
    _verificarResets();
    _agendarProximoReset();
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    super.dispose();
  }

  static const Set<String> _oldIconNames = {
    'barbell', 'water', 'pulse', 'resize', 'flame',
    'shield-checkmark', 'fitness_center', 'local_drink',
    'favorite', 'straighten', 'timer', 'emoji_events',
  };

  void _carregar() {
    final data = StorageService().getMissoes();
    if (data != null) {
      state = EstadoMissoes.fromJson(data);
    }
    _verificarResets();
    _verificarIconesAntigos();
    _verificarMissoesStale();
  }

  void _verificarIconesAntigos() {
    final temIconesAntigos = [
      ...state.diarias,
      ...state.semanais,
      ...state.personalizadas,
    ].any((m) => _oldIconNames.contains(m.icone));

    if (temIconesAntigos) {
      _regenerarTudo();
    }
  }

  void _verificarMissoesStale() {
    const dailyFontes = {
      FonteDados.treinoHoje, FonteDados.agua,
      FonteDados.cardio, FonteDados.medida,
    };
    final temFonteStale = [
      ...state.semanais,
      ...state.personalizadas,
    ].any((m) => dailyFontes.contains(m.fonte));

    if (temFonteStale) {
      _regenerarTudo();
    }
  }

  void _regenerarTudo() {
    final gamificacao = _ref.read(gamificacaoProvider);
    state = EstadoMissoes(
      diarias: eng.gerarMissoesDiarias(),
      semanais: eng.gerarMissoesSemanais(3),
      personalizadas: eng.gerarMissoesPersonalizadas(gamificacao.nivel, 3),
      ultimaDataDiaria: state.ultimaDataDiaria,
      ultimaDataSemanal: state.ultimaDataSemanal,
    );
    _salvar();
  }

  void _verificarResets() {
    final hoje = eng.obterHoje();
    final segunda = eng.obterSegundaFeira();

    if (eng.verificarResetDiario(state.ultimaDataDiaria)) {
      final diarias = eng.gerarMissoesDiarias();
      state = EstadoMissoes(
        diarias: diarias,
        semanais: state.semanais,
        personalizadas: state.personalizadas,
        ultimaDataDiaria: hoje,
        ultimaDataSemanal: state.ultimaDataSemanal,
      );
      _salvar();
    }

    if (eng.verificarResetSemanal(state.ultimaDataSemanal)) {
      final gamificacao = _ref.read(gamificacaoProvider);
      final semanais = eng.gerarMissoesSemanais(3);
      final personalizadas = eng.gerarMissoesPersonalizadas(gamificacao.nivel, 3);
      state = EstadoMissoes(
        diarias: state.diarias,
        semanais: semanais,
        personalizadas: personalizadas,
        ultimaDataDiaria: state.ultimaDataDiaria,
        ultimaDataSemanal: segunda,
      );
      _salvar();
    }
  }

  void atualizarProgresso({bool medidaRegistradaHoje = false}) {
    final coposHoje = _ref.read(aguaDiariaProvider.notifier).totalCopos;
    final minutosCardioHoje = _ref.read(cardioProvider.notifier).minutosHoje();
    final historico = _ref.read(historicoProvider);
    final treinoFeitoHoje = historico.any((t) => t.dataExecucao.startsWith(eng.obterHoje()));
    final segunda = eng.obterSegundaFeira();
    final domingo = _formatarDomingo();

    final novasDiarias = eng.calcularProgressoDiario(
      state.diarias,
      treinoFeitoHoje: treinoFeitoHoje,
      coposAguaHoje: coposHoje,
      minutosCardioHoje: minutosCardioHoje,
      medidaRegistradaHoje: medidaRegistradaHoje,
    );

    final diasTreinados = historico
        .map((t) => t.dataExecucao.split('T')[0])
        .where((d) => d.compareTo(segunda) >= 0 && d.compareTo(domingo) <= 0)
        .toSet()
        .length;

    final volume = historico
        .where((t) {
          final data = t.dataExecucao.split('T')[0];
          return data.compareTo(segunda) >= 0 && data.compareTo(domingo) <= 0;
        })
        .fold(0, (sum, t) {
      int vol = 0;
      for (final ex in t.exercicios) {
        for (final s in ex.series) {
          vol += (s.cargas * s.repeticoes).round();
        }
      }
      return sum + vol;
    });

    final minutosCardioSemana = _ref.read(cardioProvider.notifier).minutosSemana();
    final coposSemana = _ref.read(aguaDiariaProvider.notifier).coposNaSemana();

    final novasSemanais = eng.calcularProgressoSemanal(
      state.semanais,
      diasTreinadosSemana: diasTreinados,
      volumeTotalSemana: volume,
      minutosCardioSemana: minutosCardioSemana,
      coposAguaSemana: coposSemana,
    );

    final novasPersonalizadas = eng.calcularProgressoSemanal(
      state.personalizadas,
      diasTreinadosSemana: diasTreinados,
      volumeTotalSemana: volume,
      minutosCardioSemana: minutosCardioSemana,
      coposAguaSemana: coposSemana,
    );

    state = EstadoMissoes(
      diarias: novasDiarias,
      semanais: novasSemanais,
      personalizadas: novasPersonalizadas,
      ultimaDataDiaria: state.ultimaDataDiaria,
      ultimaDataSemanal: state.ultimaDataSemanal,
    );
    _salvar();
  }

  Future<void> reivindicarMissao(String configId, String tipo) async {
    final gamificacao = _ref.read(gamificacaoProvider);

    Missao? missao;
    if (tipo == 'diaria') {
      missao = state.diarias.where((m) => m.configId == configId).firstOrNull;
    } else if (tipo == 'semanal') {
      missao = state.semanais.where((m) => m.configId == configId).firstOrNull;
    } else {
      missao = state.personalizadas.where((m) => m.configId == configId).firstOrNull;
    }

    if (missao == null || !missao.concluida || missao.recompensaReivindicada) return;

    final resultado = eng.reivindicarRecompensa(missao, gamificacao);
    final xpDelta = resultado.xp - gamificacao.xp;
    final moedasDelta = resultado.moedas - gamificacao.moedas;
    if (xpDelta > 0) await _ref.read(gamificacaoProvider.notifier).adicionarXp(xpDelta);
    if (moedasDelta > 0) await _ref.read(gamificacaoProvider.notifier).adicionarMoedas(moedasDelta);

    _marcarReivindicada(configId, tipo);
  }

  void _marcarReivindicada(String configId, String tipo) {
    Missao atualizar(Missao m) {
      if (m.configId == configId) {
        return Missao(
          configId: m.configId,
          tipo: m.tipo,
          fonte: m.fonte,
          titulo: m.titulo,
          descricao: m.descricao,
          icone: m.icone,
          progressoAtual: m.progressoAtual,
          progressoMaximo: m.progressoMaximo,
          concluida: m.concluida,
          recompensaReivindicada: true,
          recompensa: m.recompensa,
        );
      }
      return m;
    }

    state = EstadoMissoes(
      diarias: state.diarias.map(atualizar).toList(),
      semanais: state.semanais.map(atualizar).toList(),
      personalizadas: state.personalizadas.map(atualizar).toList(),
      ultimaDataDiaria: state.ultimaDataDiaria,
      ultimaDataSemanal: state.ultimaDataSemanal,
    );
    _salvar();
  }

  bool get bonusDiarioDisponivel => eng.verificarBonusDiario(state.diarias);

  String _formatarDomingo() {
    final now = DateTime.now();
    final diffToSunday = 7 - now.weekday;
    final sunday = now.add(Duration(days: diffToSunday));
    return '${sunday.year}-${sunday.month.toString().padLeft(2, '0')}-${sunday.day.toString().padLeft(2, '0')}';
  }

  Future<void> _salvar() async {
    final data = state.toJson();
    await StorageService().saveMissoes(data);
    CloudSync().saveMissoes(data);
  }
}

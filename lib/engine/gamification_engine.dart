// ignore_for_file: unnecessary_cast
import 'package:treino_mais/models/gamification.dart';
import 'package:treino_mais/models/treino.dart';

int calcularPEMusculacao(List<TreinoExercicioExecucao> exercicios, double pesoUsuario) {
  if (pesoUsuario <= 0) return 0;
  double peTotal = 0;
  final pesoDivisor = pesoUsuario / 10;

  for (final ex in exercicios) {
    for (final serie in ex.series) {
      if (serie.cargas > 0 && serie.repeticoes > 0) {
        peTotal += (serie.cargas * serie.repeticoes) / pesoDivisor;
      }
    }
  }

  return peTotal.round();
}

int calcularPECardio(int duracaoMin, int calorias) {
  if (duracaoMin <= 0 || calorias <= 0) return 0;
  return ((duracaoMin * calorias) / 100).round();
}

int calcularPEAgua(int copos, {int pePorCopo = 2}) {
  return copos * pePorCopo;
}

double obterBonusStreak(int streak) {
  double bonus = 0;
  for (final tier in streakBonus) {
    if (streak >= (tier['dias'] as int)) {
      bonus = (tier['bonus'] as num).toDouble();
    }
  }
  return bonus;
}

String obterLabelBonusStreak(int streak) {
  String label = '';
  for (final tier in streakBonus) {
    if (streak >= (tier['dias'] as int)) {
      label = tier['label'] as String;
    }
  }
  return label;
}

int calcularStreak(List<String> historicoDatas) {
  if (historicoDatas.isEmpty) return 0;

  final datasUnicas = historicoDatas
      .map((d) => d.split('T')[0])
      .toSet()
      .toList()
    ..sort()
    ..reversed;

  final hoje = _formatarDataHoje();
  final ontem = _formatarData(DateTime.now().subtract(const Duration(days: 1)));

  if (datasUnicas.first != hoje && datasUnicas.first != ontem) {
    return 0;
  }

  int streak = 1;
  DateTime dataAtual = DateTime.parse(datasUnicas.first);

  for (int i = 1; i < datasUnicas.length; i++) {
    final dataAnterior = dataAtual.subtract(const Duration(days: 1));
    final dataAnteriorStr = _formatarData(dataAnterior);

    if (datasUnicas[i] == dataAnteriorStr) {
      streak++;
      dataAtual = dataAnterior;
    } else {
      break;
    }
  }

  return streak;
}

ResultadoTreino processarTreinoEngine(
  Personagem personagem,
  List<TreinoExercicioExecucao> exercicios,
  double pesoUsuario,
  int coposAguaHoje,
) {
  final peBruto = calcularPEMusculacao(exercicios, pesoUsuario);
  final peAgua = calcularPEAgua(coposAguaHoje);
  final peTotalBruto = peBruto + peAgua;

  final streakBonusVal = obterBonusStreak(personagem.streak);
  final peComBonus = (peTotalBruto * (1 + streakBonusVal + personagem.bonusPE)).round();
  final peLimitado = peComBonus.clamp(0, 500);

  final moedasGanhas = (10 + peLimitado * 0.05).round();

  int xpRestante = personagem.xp + peLimitado;
  int nivelNovo = personagem.nivel;
  int xpProximoNivel = personagem.xpProximoNivel;
  bool subiuNivel = false;
  int pontosAtributoGanhos = 0;

  while (xpRestante >= xpProximoNivel) {
    xpRestante -= xpProximoNivel;
    nivelNovo++;
    xpProximoNivel = Personagem.calcularXpProximoNivel(nivelNovo);
    subiuNivel = true;
    pontosAtributoGanhos++;
  }

  final hoje = _formatarDataHoje();

  int streakNovo = 1;
  if (personagem.ultimoDiaTreino != null && personagem.ultimoDiaTreino!.isNotEmpty) {
    final ultimo = DateTime.parse('${personagem.ultimoDiaTreino}T12:00:00');
    final hojeDate = DateTime.parse('${hoje}T12:00:00');
    final diffDias = hojeDate.difference(ultimo).inDays;
    if (diffDias == 0) {
      streakNovo = personagem.streak;
    } else if (diffDias == 1) {
      streakNovo = personagem.streak + 1;
    } else {
      streakNovo = 1;
    }
  }

  return ResultadoTreino(
    peGanho: peLimitado,
    moedasGanhas: moedasGanhas,
    subiuNivel: subiuNivel,
    nivelAnterior: personagem.nivel,
    nivelNovo: nivelNovo,
    xpRestante: xpRestante,
    xpProximoNivelFinal: xpProximoNivel,
    streakAtual: streakNovo,
    streakBonus: streakBonusVal,
    pontosAtributoGanhos: pontosAtributoGanhos,
  );
}

Personagem atualizarPersonagemAposTreino(
  Personagem personagem,
  ResultadoTreino resultado,
) {
  return personagem.copyWith(
    nivel: resultado.nivelNovo,
    xp: resultado.xpRestante,
    xpProximoNivel: resultado.xpProximoNivelFinal,
    moedas: personagem.moedas + resultado.moedasGanhas,
    streak: resultado.streakAtual,
    ultimoDiaTreino: _formatarDataHoje(),
    atributos: personagem.atributos.copyWith(
      pontosDisponiveis: personagem.atributos.pontosDisponiveis + resultado.pontosAtributoGanhos,
    ),
  );
}

Atributos? distribuirAtributo(Atributos atributos, String atributo) {
  if (atributos.pontosDisponiveis <= 0) return null;

  switch (atributo) {
    case 'forca':
      return atributos.copyWith(
        forca: atributos.forca + 1,
        pontosDisponiveis: atributos.pontosDisponiveis - 1,
      );
    case 'vigor':
      return atributos.copyWith(
        vigor: atributos.vigor + 1,
        pontosDisponiveis: atributos.pontosDisponiveis - 1,
      );
    case 'agilidade':
      return atributos.copyWith(
        agilidade: atributos.agilidade + 1,
        pontosDisponiveis: atributos.pontosDisponiveis - 1,
      );
  }
  return null;
}

double calcularAtaque(Atributos atributos) => 5 + atributos.forca * 1.5;
double calcularDefesa(Atributos atributos) => atributos.vigor * 0.02;
double calcularChanceCritico(Atributos atributos) => 0.1 + atributos.agilidade * 0.01;
double calcularChanceEsquiva(Atributos atributos) => 0.1 + atributos.agilidade * 0.01;

String _formatarData(DateTime d) {
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

String _formatarDataHoje() => _formatarData(DateTime.now());

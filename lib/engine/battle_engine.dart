import 'dart:math';
import 'package:treino_mais/models/gamification.dart';
import 'package:treino_mais/models/battle.dart';
import 'package:treino_mais/engine/gamification_engine.dart' as ge;

Personagem inicializarHp(Personagem personagem) {
  final hpMax = Personagem.calcularHpMaximo(personagem.nivel, personagem.atributos.vigor);
  return personagem.copyWith(hpAtual: hpMax, hpMaximo: hpMax);
}

ResultadoBatalha simularBatalha(
  Personagem personagem,
  Bioma bioma,
  int missoesCompletas,
  int totalMissoes,
) {
  final rng = Random();
  final turnos = <TurnoBatalha>[];
  int hpJogador = personagem.hpAtual;
  int hpInimigo = bioma.inimigo.hp;

  final ataqueJogador = ge.calcularAtaque(personagem.atributos);
  final defesaJogador = ge.calcularDefesa(personagem.atributos);
  final chanceCritico = ge.calcularChanceCritico(personagem.atributos);
  final chanceEsquiva = ge.calcularChanceEsquiva(personagem.atributos);

  final bonusProgresso = 1 + (missoesCompletas / totalMissoes) * 0.5;
  final bonusNivel = 1 + personagem.nivel * 0.05;
  final bonusCompleto = missoesCompletas >= totalMissoes ? 2.0 : 1.0;

  final danoBase = ataqueJogador * bonusProgresso * bonusNivel * bonusCompleto +
      personagem.bonusDano * 2;

  while (hpJogador > 0 && hpInimigo > 0) {
    final critico = rng.nextDouble() < chanceCritico;
    var danoJogador = (danoBase * (critico ? 2 : 1) * (0.9 + rng.nextDouble() * 0.2)).round();
    hpInimigo = max(0, hpInimigo - danoJogador);

    turnos.add(TurnoBatalha(
      atacante: 'jogador',
      dano: danoJogador,
      critico: critico,
      esquivou: false,
      hpInimigo: hpInimigo,
      hpJogador: hpJogador,
    ));

    if (hpInimigo <= 0) break;

    final esquivou = rng.nextDouble() < chanceEsquiva;
    final danoInimigo = esquivou
        ? 0
        : (bioma.inimigo.ataque * (1 - defesaJogador) * (0.9 + rng.nextDouble() * 0.2)).round();
    hpJogador = max(0, hpJogador - danoInimigo);

    turnos.add(TurnoBatalha(
      atacante: 'inimigo',
      dano: danoInimigo,
      critico: false,
      esquivou: esquivou,
      hpInimigo: hpInimigo,
      hpJogador: hpJogador,
    ));
  }

  final vitoria = hpInimigo <= 0;
  final biomaIdx = biomas.indexWhere((b) => b.id == bioma.id);
  final biomaConquistado = vitoria && biomaIdx >= 0 && personagem.nivel >= bioma.nivelMinimo;

  return ResultadoBatalha(
    vitoria: vitoria,
    turnos: turnos,
    recompensas: bioma.recompensas,
    biomaConquistado: biomaConquistado,
  );
}

({Personagem personagem, ProgressaoJornada progressao}) aplicarRecompensasBatalha(
  ResultadoBatalha resultado,
  Personagem personagem,
  ProgressaoJornada progressao,
) {
  if (!resultado.vitoria) {
    return (
      personagem: personagem.copyWith(
        moedas: max(0, personagem.moedas - 10),
      ),
      progressao: progressao,
    );
  }

  final r = resultado.recompensas;
  final proximoIdx = progressao.biomaAtualIndex + 1;
  final biomaConquistado = progressao.missoesCompletas >=
          biomas[progressao.biomaAtualIndex].totalMissoes &&
      proximoIdx < biomas.length;

  return (
    personagem: personagem.copyWith(
      moedas: personagem.moedas + r.moedas,
      xp: personagem.xp + r.pe,
      gems: personagem.gems + r.gems,
      atributos: personagem.atributos.copyWith(
        pontosDisponiveis: personagem.atributos.pontosDisponiveis + r.pontosAtributo,
      ),
    ),
    progressao: ProgressaoJornada(
      biomaAtualIndex: biomaConquistado ? proximoIdx : progressao.biomaAtualIndex,
      missoesCompletas: biomaConquistado ? 0 : progressao.missoesCompletas,
      batalhasVencidas: progressao.batalhasVencidas + 1,
    ),
  );
}

class Inimigo {
  final String nome;
  final int hp;
  final int ataque;
  final String icone;

  const Inimigo({
    required this.nome,
    required this.hp,
    required this.ataque,
    required this.icone,
  });

  factory Inimigo.fromJson(Map<String, dynamic> json) => Inimigo(
    nome: json['nome'] as String,
    hp: json['hp'] as int,
    ataque: json['ataque'] as int,
    icone: json['icone'] as String,
  );

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'hp': hp,
    'ataque': ataque,
    'icone': icone,
  };
}

class RecompensasBioma {
  final int moedas;
  final int pe;
  final int pontosAtributo;
  final int gems;

  const RecompensasBioma({
    required this.moedas,
    required this.pe,
    required this.pontosAtributo,
    required this.gems,
  });

  factory RecompensasBioma.fromJson(Map<String, dynamic> json) => RecompensasBioma(
    moedas: json['moedas'] as int? ?? 0,
    pe: json['pe'] as int? ?? 0,
    pontosAtributo: json['pontosAtributo'] as int? ?? 0,
    gems: json['gems'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'moedas': moedas,
    'pe': pe,
    'pontosAtributo': pontosAtributo,
    'gems': gems,
  };
}

class Bioma {
  final String id;
  final String nome;
  final int nivelMinimo;
  final int nivelMaximo;
  final Inimigo inimigo;
  final int totalMissoes;
  final RecompensasBioma recompensas;
  final String cor;
  final String icone;

  const Bioma({
    required this.id,
    required this.nome,
    required this.nivelMinimo,
    required this.nivelMaximo,
    required this.inimigo,
    required this.totalMissoes,
    required this.recompensas,
    required this.cor,
    required this.icone,
  });

  factory Bioma.fromJson(Map<String, dynamic> json) => Bioma(
    id: json['id'] as String,
    nome: json['nome'] as String,
    nivelMinimo: json['nivelMinimo'] as int,
    nivelMaximo: json['nivelMaximo'] as int,
    inimigo: Inimigo.fromJson(json['inimigo'] as Map<String, dynamic>),
    totalMissoes: json['totalMissoes'] as int,
    recompensas: RecompensasBioma.fromJson(json['recompensas'] as Map<String, dynamic>),
    cor: json['cor'] as String,
    icone: json['icone'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'nivelMinimo': nivelMinimo,
    'nivelMaximo': nivelMaximo,
    'inimigo': inimigo.toJson(),
    'totalMissoes': totalMissoes,
    'recompensas': recompensas.toJson(),
    'cor': cor,
    'icone': icone,
  };
}

class ProgressaoJornada {
  final int biomaAtualIndex;
  final int missoesCompletas;
  final int batalhasVencidas;

  const ProgressaoJornada({
    this.biomaAtualIndex = 0,
    this.missoesCompletas = 0,
    this.batalhasVencidas = 0,
  });

  factory ProgressaoJornada.fromJson(Map<String, dynamic> json) => ProgressaoJornada(
    biomaAtualIndex: json['biomaAtualIndex'] as int? ?? 0,
    missoesCompletas: json['missoesCompletas'] as int? ?? 0,
    batalhasVencidas: json['batalhasVencidas'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'biomaAtualIndex': biomaAtualIndex,
    'missoesCompletas': missoesCompletas,
    'batalhasVencidas': batalhasVencidas,
  };
}

class TurnoBatalha {
  final String atacante;
  final int dano;
  final bool critico;
  final bool esquivou;
  final int hpInimigo;
  final int hpJogador;

  const TurnoBatalha({
    required this.atacante,
    required this.dano,
    required this.critico,
    required this.esquivou,
    required this.hpInimigo,
    required this.hpJogador,
  });
}

class ResultadoBatalha {
  final bool vitoria;
  final List<TurnoBatalha> turnos;
  final RecompensasBioma recompensas;
  final bool biomaConquistado;

  const ResultadoBatalha({
    required this.vitoria,
    required this.turnos,
    required this.recompensas,
    required this.biomaConquistado,
  });
}

const List<Bioma> biomas = [
  Bioma(
    id: 'acampamento',
    nome: 'Acampamento',
    nivelMinimo: 1,
    nivelMaximo: 5,
    inimigo: Inimigo(nome: 'Lobo Selvagem', hp: 500, ataque: 8, icone: 'paw'),
    totalMissoes: 5,
    recompensas: RecompensasBioma(moedas: 50, pe: 200, pontosAtributo: 0, gems: 0),
    cor: '#4CAF50',
    icone: 'camp',
  ),
  Bioma(
    id: 'templo_forca',
    nome: 'Templo da Força',
    nivelMinimo: 6,
    nivelMaximo: 10,
    inimigo: Inimigo(nome: 'Dragão de Ferro', hp: 800, ataque: 15, icone: 'flame'),
    totalMissoes: 5,
    recompensas: RecompensasBioma(moedas: 100, pe: 400, pontosAtributo: 1, gems: 0),
    cor: '#FF9800',
    icone: 'fitness',
  ),
  Bioma(
    id: 'cidadela',
    nome: 'Cidadela dos Campeões',
    nivelMinimo: 11,
    nivelMaximo: 20,
    inimigo: Inimigo(nome: 'Rei Zumbi', hp: 1200, ataque: 25, icone: 'skull'),
    totalMissoes: 5,
    recompensas: RecompensasBioma(moedas: 200, pe: 600, pontosAtributo: 2, gems: 0),
    cor: '#9C27B0',
    icone: 'shield',
  ),
  Bioma(
    id: 'castelo_heroi',
    nome: 'Castelo do Herói',
    nivelMinimo: 21,
    nivelMaximo: 99,
    inimigo: Inimigo(nome: 'Demônio Final', hp: 2000, ataque: 40, icone: 'skull-outline'),
    totalMissoes: 5,
    recompensas: RecompensasBioma(moedas: 500, pe: 1000, pontosAtributo: 0, gems: 10),
    cor: '#F44336',
    icone: 'castle',
  ),
];

Bioma obterBiomaAtual(ProgressaoJornada progressao) {
  return biomas[progressao.biomaAtualIndex.clamp(0, biomas.length - 1)];
}

bool proximoBiomaDesbloqueado(ProgressaoJornada progressao) {
  final proximo = progressao.biomaAtualIndex + 1;
  if (proximo >= biomas.length) return false;
  return progressao.missoesCompletas >= biomas[progressao.biomaAtualIndex].totalMissoes;
}

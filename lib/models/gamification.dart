class Atributos {
  final int forca;
  final int vigor;
  final int agilidade;
  final int pontosDisponiveis;

  const Atributos({
    this.forca = 5,
    this.vigor = 5,
    this.agilidade = 5,
    this.pontosDisponiveis = 0,
  });

  factory Atributos.fromJson(Map<String, dynamic> json) => Atributos(
    forca: json['forca'] as int? ?? 5,
    vigor: json['vigor'] as int? ?? 5,
    agilidade: json['agilidade'] as int? ?? 5,
    pontosDisponiveis: json['pontosDisponiveis'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'forca': forca,
    'vigor': vigor,
    'agilidade': agilidade,
    'pontosDisponiveis': pontosDisponiveis,
  };

  Atributos copyWith({
    int? forca,
    int? vigor,
    int? agilidade,
    int? pontosDisponiveis,
  }) => Atributos(
    forca: forca ?? this.forca,
    vigor: vigor ?? this.vigor,
    agilidade: agilidade ?? this.agilidade,
    pontosDisponiveis: pontosDisponiveis ?? this.pontosDisponiveis,
  );
}

class Personagem {
  final String id;
  final int nivel;
  final int xp;
  final int xpProximoNivel;
  final int moedas;
  final int gems;
  final int streak;
  final String? ultimoDiaTreino;
  final Atributos atributos;
  final int cicloAtual;
  final double bonusDano;
  final double bonusPE;
  final String dataCriacao;
  final int hpAtual;
  final int hpMaximo;

  const Personagem({
    required this.id,
    required this.nivel,
    required this.xp,
    required this.xpProximoNivel,
    required this.moedas,
    required this.gems,
    required this.streak,
    this.ultimoDiaTreino,
    required this.atributos,
    required this.cicloAtual,
    required this.bonusDano,
    required this.bonusPE,
    required this.dataCriacao,
    required this.hpAtual,
    required this.hpMaximo,
  });

  factory Personagem.fromJson(Map<String, dynamic> json) => Personagem(
    id: json['id'] as String,
    nivel: json['nivel'] as int? ?? 1,
    xp: json['xp'] as int? ?? 0,
    xpProximoNivel: json['xpProximoNivel'] as int? ?? 500,
    moedas: json['moedas'] as int? ?? 0,
    gems: json['gems'] as int? ?? 0,
    streak: json['streak'] as int? ?? 0,
    ultimoDiaTreino: json['ultimoDiaTreino'] as String?,
    atributos: Atributos.fromJson(json['atributos'] as Map<String, dynamic>? ?? {}),
    cicloAtual: json['cicloAtual'] as int? ?? 1,
    bonusDano: (json['bonusDano'] as num?)?.toDouble() ?? 0,
    bonusPE: (json['bonusPE'] as num?)?.toDouble() ?? 0,
    dataCriacao: json['dataCriacao'] as String? ?? '',
    hpAtual: json['hpAtual'] as int? ?? 150,
    hpMaximo: json['hpMaximo'] as int? ?? 150,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nivel': nivel,
    'xp': xp,
    'xpProximoNivel': xpProximoNivel,
    'moedas': moedas,
    'gems': gems,
    'streak': streak,
    'ultimoDiaTreino': ultimoDiaTreino,
    'atributos': atributos.toJson(),
    'cicloAtual': cicloAtual,
    'bonusDano': bonusDano,
    'bonusPE': bonusPE,
    'dataCriacao': dataCriacao,
    'hpAtual': hpAtual,
    'hpMaximo': hpMaximo,
  };

  Personagem copyWith({
    int? nivel,
    int? xp,
    int? xpProximoNivel,
    int? moedas,
    int? gems,
    int? streak,
    String? ultimoDiaTreino,
    Atributos? atributos,
    int? cicloAtual,
    double? bonusDano,
    double? bonusPE,
    int? hpAtual,
    int? hpMaximo,
  }) => Personagem(
    id: id,
    nivel: nivel ?? this.nivel,
    xp: xp ?? this.xp,
    xpProximoNivel: xpProximoNivel ?? this.xpProximoNivel,
    moedas: moedas ?? this.moedas,
    gems: gems ?? this.gems,
    streak: streak ?? this.streak,
    ultimoDiaTreino: ultimoDiaTreino ?? this.ultimoDiaTreino,
    atributos: atributos ?? this.atributos,
    cicloAtual: cicloAtual ?? this.cicloAtual,
    bonusDano: bonusDano ?? this.bonusDano,
    bonusPE: bonusPE ?? this.bonusPE,
    dataCriacao: dataCriacao,
    hpAtual: hpAtual ?? this.hpAtual,
    hpMaximo: hpMaximo ?? this.hpMaximo,
  );

  static Personagem criarPadrao(String id) {
    final hpMaximo = 100 + 5 * 5;
    return Personagem(
      id: id,
      nivel: 1,
      xp: 0,
      xpProximoNivel: calcularXpProximoNivel(1),
      moedas: 0,
      gems: 0,
      streak: 0,
      atributos: const Atributos(),
      cicloAtual: 1,
      bonusDano: 0,
      bonusPE: 0,
      dataCriacao: DateTime.now().toIso8601String(),
      hpAtual: hpMaximo,
      hpMaximo: hpMaximo,
    );
  }

  static int calcularXpProximoNivel(int nivel) => nivel * 100 + 500;

  static int calcularHpMaximo(int nivel, int vigor) => 100 + nivel * 10 + vigor * 5;
}

class ResultadoTreino {
  final int peGanho;
  final int moedasGanhas;
  final bool subiuNivel;
  final int nivelAnterior;
  final int nivelNovo;
  final int xpRestante;
  final int xpProximoNivelFinal;
  final int streakAtual;
  final double streakBonus;
  final int pontosAtributoGanhos;

  const ResultadoTreino({
    required this.peGanho,
    required this.moedasGanhas,
    required this.subiuNivel,
    required this.nivelAnterior,
    required this.nivelNovo,
    required this.xpRestante,
    required this.xpProximoNivelFinal,
    required this.streakAtual,
    required this.streakBonus,
    required this.pontosAtributoGanhos,
  });
}

const Map<String, dynamic> atributosConfig = {
  'forca': {'nome': 'Força', 'cor': '#FF6B6B', 'descricao': '+1.5 de ataque por ponto'},
  'vigor': {'nome': 'Vigor', 'cor': '#4CAF50', 'descricao': '-2% de dano recebido por ponto'},
  'agilidade': {'nome': 'Agilidade', 'cor': '#2196F3', 'descricao': '+1% chance de crítico/esquiva por ponto'},
};

const List<Map<String, dynamic>> streakBonus = [
  {'dias': 3, 'bonus': 0.1, 'label': '+10% PE'},
  {'dias': 7, 'bonus': 0.2, 'label': '+20% PE'},
  {'dias': 14, 'bonus': 0.3, 'label': '+30% PE'},
  {'dias': 30, 'bonus': 0.5, 'label': '+50% PE'},
];

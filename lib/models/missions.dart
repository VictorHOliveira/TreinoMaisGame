enum TipoMissao { diaria, semanal, personalizada }

enum FonteDados {
  treinoHoje,
  agua,
  cardio,
  medida,
  treinoSemanal,
  volumeSemanal,
  cardioSemanal,
  aguaSemanal;

  static FonteDados fromString(String value) {
    return FonteDados.values.firstWhere(
      (e) => e.name == value,
      orElse: () => FonteDados.treinoHoje,
    );
  }
}

class MissaoRecompensa {
  final int pe;
  final int moedas;

  const MissaoRecompensa({required this.pe, required this.moedas});

  factory MissaoRecompensa.fromJson(Map<String, dynamic> json) => MissaoRecompensa(
    pe: json['pe'] as int? ?? 0,
    moedas: json['moedas'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {'pe': pe, 'moedas': moedas};
}

class Missao {
  final String configId;
  final TipoMissao tipo;
  final FonteDados fonte;
  final String titulo;
  final String descricao;
  final String icone;
  final int progressoAtual;
  final int progressoMaximo;
  final bool concluida;
  final bool recompensaReivindicada;
  final MissaoRecompensa recompensa;

  const Missao({
    required this.configId,
    required this.tipo,
    required this.fonte,
    required this.titulo,
    required this.descricao,
    required this.icone,
    required this.progressoAtual,
    required this.progressoMaximo,
    this.concluida = false,
    this.recompensaReivindicada = false,
    required this.recompensa,
  });

  double get progressoPercent =>
      progressoMaximo > 0 ? (progressoAtual / progressoMaximo).clamp(0.0, 1.0) : 0.0;

  factory Missao.fromJson(Map<String, dynamic> json) => Missao(
    configId: json['configId'] as String,
    tipo: TipoMissao.values.firstWhere((e) => e.name == json['tipo']),
    fonte: FonteDados.fromString(json['fonte'] as String),
    titulo: json['titulo'] as String,
    descricao: json['descricao'] as String,
    icone: json['icone'] as String,
    progressoAtual: json['progressoAtual'] as int? ?? 0,
    progressoMaximo: json['progressoMaximo'] as int? ?? 1,
    concluida: json['concluida'] as bool? ?? false,
    recompensaReivindicada: json['recompensaReivindicada'] as bool? ?? false,
    recompensa: MissaoRecompensa.fromJson(json['recompensa'] as Map<String, dynamic>? ?? {}),
  );

  Map<String, dynamic> toJson() => {
    'configId': configId,
    'tipo': tipo.name,
    'fonte': fonte.name,
    'titulo': titulo,
    'descricao': descricao,
    'icone': icone,
    'progressoAtual': progressoAtual,
    'progressoMaximo': progressoMaximo,
    'concluida': concluida,
    'recompensaReivindicada': recompensaReivindicada,
    'recompensa': recompensa.toJson(),
  };
}

class EstadoMissoes {
  final List<Missao> diarias;
  final List<Missao> semanais;
  final List<Missao> personalizadas;
  final String ultimaDataDiaria;
  final String ultimaDataSemanal;

  const EstadoMissoes({
    this.diarias = const [],
    this.semanais = const [],
    this.personalizadas = const [],
    this.ultimaDataDiaria = '',
    this.ultimaDataSemanal = '',
  });

  factory EstadoMissoes.fromJson(Map<String, dynamic> json) => EstadoMissoes(
    diarias: (json['diarias'] as List?)?.map((m) => Missao.fromJson(m)).toList() ?? [],
    semanais: (json['semanais'] as List?)?.map((m) => Missao.fromJson(m)).toList() ?? [],
    personalizadas: (json['personalizadas'] as List?)?.map((m) => Missao.fromJson(m)).toList() ?? [],
    ultimaDataDiaria: json['ultimaDataDiaria'] as String? ?? '',
    ultimaDataSemanal: json['ultimaDataSemanal'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'diarias': diarias.map((m) => m.toJson()).toList(),
    'semanais': semanais.map((m) => m.toJson()).toList(),
    'personalizadas': personalizadas.map((m) => m.toJson()).toList(),
    'ultimaDataDiaria': ultimaDataDiaria,
    'ultimaDataSemanal': ultimaDataSemanal,
  };
}

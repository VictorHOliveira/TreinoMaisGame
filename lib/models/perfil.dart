import 'package:treino_mais/models/treino.dart';

class PerfilUsuario {
  final String nome;
  final String idade;
  final String altura;
  final String nivel;
  final List<String> objetivo;
  final String diasPorSemana;
  final String? fotoUri;

  const PerfilUsuario({
    required this.nome,
    required this.idade,
    required this.altura,
    required this.nivel,
    required this.objetivo,
    required this.diasPorSemana,
    this.fotoUri,
  });

  factory PerfilUsuario.fromJson(Map<String, dynamic> json) => PerfilUsuario(
    nome: json['nome'] as String? ?? '',
    idade: json['idade'] as String? ?? '',
    altura: json['altura'] as String? ?? '',
    nivel: json['nivel'] as String? ?? 'iniciante',
    objetivo: (json['objetivo'] as List?)?.map((e) => e as String).toList() ?? [],
    diasPorSemana: json['diasPorSemana'] as String? ?? '3',
    fotoUri: json['fotoUri'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'idade': idade,
    'altura': altura,
    'nivel': nivel,
    'objetivo': objetivo,
    'diasPorSemana': diasPorSemana,
    if (fotoUri != null) 'fotoUri': fotoUri,
  };

  PerfilUsuario copyWith({
    String? nome,
    String? idade,
    String? altura,
    String? nivel,
    List<String>? objetivo,
    String? diasPorSemana,
    String? fotoUri,
    bool clearFoto = false,
  }) => PerfilUsuario(
    nome: nome ?? this.nome,
    idade: idade ?? this.idade,
    altura: altura ?? this.altura,
    nivel: nivel ?? this.nivel,
    objetivo: objetivo ?? this.objetivo,
    diasPorSemana: diasPorSemana ?? this.diasPorSemana,
    fotoUri: clearFoto ? null : (fotoUri ?? this.fotoUri),
  );
}

class RecordeExercicio {
  final double carga;
  final int repeticoes;
  final String data;

  const RecordeExercicio({
    required this.carga,
    required this.repeticoes,
    required this.data,
  });

  factory RecordeExercicio.fromJson(Map<String, dynamic> json) => RecordeExercicio(
    carga: (json['carga'] as num).toDouble(),
    repeticoes: json['repeticoes'] as int,
    data: json['data'] as String,
  );

  Map<String, dynamic> toJson() => {
    'cargas': carga,
    'repeticoes': repeticoes,
    'data': data,
  };
}

class MedidaCorporal {
  final String id;
  final String data;
  final String peso;
  final String cintura;
  final String? braco;
  final String? bracoEsq;
  final String? bracoDir;
  final String? coxa;
  final String? coxaEsq;
  final String? coxaDir;
  final String peito;
  final String? gorduraCorporal;

  const MedidaCorporal({
    required this.id,
    required this.data,
    required this.peso,
    required this.cintura,
    this.braco,
    this.bracoEsq,
    this.bracoDir,
    this.coxa,
    this.coxaEsq,
    this.coxaDir,
    required this.peito,
    this.gorduraCorporal,
  });

  factory MedidaCorporal.fromJson(Map<String, dynamic> json) => MedidaCorporal(
    id: json['id'] as String,
    data: json['data'] as String,
    peso: json['peso'] as String,
    cintura: json['cintura'] as String,
    braco: json['braco'] as String?,
    bracoEsq: json['bracoEsq'] as String?,
    bracoDir: json['bracoDir'] as String?,
    coxa: json['coxa'] as String?,
    coxaEsq: json['coxaEsq'] as String?,
    coxaDir: json['coxaDir'] as String?,
    peito: json['peito'] as String,
    gorduraCorporal: json['gorduraCorporal'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'data': data,
    'peso': peso,
    'cintura': cintura,
    if (braco != null) 'braco': braco,
    if (bracoEsq != null) 'bracoEsq': bracoEsq,
    if (bracoDir != null) 'bracoDir': bracoDir,
    if (coxa != null) 'coxa': coxa,
    if (coxaEsq != null) 'coxaEsq': coxaEsq,
    if (coxaDir != null) 'coxaDir': coxaDir,
    'peito': peito,
    if (gorduraCorporal != null) 'gorduraCorporal': gorduraCorporal,
  };
}

class ConfigAgua {
  final bool notificacaoAtivada;
  final int intervaloMinutos;
  final int copoMl;
  final int metaDiaria;

  const ConfigAgua({
    this.notificacaoAtivada = true,
    this.intervaloMinutos = 60,
    this.copoMl = 250,
    this.metaDiaria = 2000,
  });

  factory ConfigAgua.fromJson(Map<String, dynamic> json) => ConfigAgua(
    notificacaoAtivada: json['notificacaoAtivada'] as bool? ?? true,
    intervaloMinutos: json['intervaloMinutos'] as int? ?? 60,
    copoMl: json['copoMl'] as int? ?? 250,
    metaDiaria: json['metaDiaria'] as int? ?? 2000,
  );

  Map<String, dynamic> toJson() => {
    'notificacaoAtivada': notificacaoAtivada,
    'intervaloMinutos': intervaloMinutos,
    'copoMl': copoMl,
    'metaDiaria': metaDiaria,
  };
}

class CopoAgua {
  final String timestamp;
  final int ml;

  const CopoAgua({required this.timestamp, required this.ml});

  factory CopoAgua.fromJson(Map<String, dynamic> json) => CopoAgua(
    timestamp: json['timestamp'] as String,
    ml: json['ml'] as int,
  );

  Map<String, dynamic> toJson() => {'timestamp': timestamp, 'ml': ml};
}

class RegistroAguaDiario {
  final String data;
  final List<CopoAgua> copos;

  const RegistroAguaDiario({required this.data, required this.copos});

  int get totalMl => copos.fold(0, (sum, c) => sum + c.ml);

  factory RegistroAguaDiario.fromJson(Map<String, dynamic> json) => RegistroAguaDiario(
    data: json['data'] as String,
    copos: (json['copos'] as List)
        .map((c) => CopoAgua.fromJson(c as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'data': data,
    'copos': copos.map((c) => c.toJson()).toList(),
  };
}

enum TipoCardio {
  bicicleta,
  caminhada,
  corrida,
  natacao,
  pularCorda,
  eliptico,
  bikeErgometrica,
  outro;

  String get label {
    switch (this) {
      case TipoCardio.bicicleta: return 'Bicicleta';
      case TipoCardio.caminhada: return 'Caminhada';
      case TipoCardio.corrida: return 'Corrida';
      case TipoCardio.natacao: return 'Natação';
      case TipoCardio.pularCorda: return 'Pular Corda';
      case TipoCardio.eliptico: return 'Elíptico';
      case TipoCardio.bikeErgometrica: return 'Bike Ergométrica';
      case TipoCardio.outro: return 'Outro';
    }
  }

  static TipoCardio fromString(String value) {
    return TipoCardio.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TipoCardio.outro,
    );
  }
}

class CardioEntry {
  final String id;
  final String data;
  final TipoCardio tipo;
  final String? tipoOutro;
  final int duracaoMinutos;
  final int calorias;
  final double? distanciaKm;
  final String? observacao;
  final String timestamp;

  const CardioEntry({
    required this.id,
    required this.data,
    required this.tipo,
    this.tipoOutro,
    required this.duracaoMinutos,
    required this.calorias,
    this.distanciaKm,
    this.observacao,
    required this.timestamp,
  });

  factory CardioEntry.fromJson(Map<String, dynamic> json) => CardioEntry(
    id: json['id'] as String,
    data: json['data'] as String,
    tipo: TipoCardio.fromString(json['tipo'] as String),
    tipoOutro: json['tipoOutro'] as String?,
    duracaoMinutos: json['duracaoMinutos'] as int,
    calorias: json['calorias'] as int,
    distanciaKm: (json['distanciaKm'] as num?)?.toDouble(),
    observacao: json['observacao'] as String?,
    timestamp: json['timestamp'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'data': data,
    'tipo': tipo.name,
    if (tipoOutro != null) 'tipoOutro': tipoOutro,
    'duracaoMinutos': duracaoMinutos,
    'calorias': calorias,
    if (distanciaKm != null) 'distanciaKm': distanciaKm,
    if (observacao != null) 'observacao': observacao,
    'timestamp': timestamp,
  };
}

class ExercicioExecucaoSerie {
  final double cargas;
  final int repeticoes;
  final bool concluida;

  const ExercicioExecucaoSerie({
    required this.cargas,
    required this.repeticoes,
    this.concluida = false,
  });

  factory ExercicioExecucaoSerie.fromJson(Map<String, dynamic> json) =>
      ExercicioExecucaoSerie(
        cargas: (json['cargas'] as num).toDouble(),
        repeticoes: json['repeticoes'] as int,
        concluida: json['concluida'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
    'cargas': cargas,
    'repeticoes': repeticoes,
    'concluida': concluida,
  };
}

class ExercicioExecucao {
  final String exercicioId;
  final String nome;
  final String musculo;
  final String icone;
  final String corGrupo;
  final String? imageUrl;
  final int descanso;
  final int descansoRestante;
  final List<SerieResultado> anterior;
  final List<ExercicioExecucaoSerie> series;

  const ExercicioExecucao({
    required this.exercicioId,
    required this.nome,
    required this.musculo,
    required this.icone,
    required this.corGrupo,
    this.imageUrl,
    required this.descanso,
    this.descansoRestante = 0,
    this.anterior = const [],
    required this.series,
  });
}

class Exercicio {
  final String id;
  final String nome;
  final String musculo;
  final String icone;
  final String corGrupo;
  final String descricao;
  final String? equipamento;
  final bool? personalizado;
  final String? imageUrl;

  const Exercicio({
    required this.id,
    required this.nome,
    required this.musculo,
    required this.icone,
    required this.corGrupo,
    required this.descricao,
    this.equipamento,
    this.personalizado,
    this.imageUrl,
  });

  factory Exercicio.fromJson(Map<String, dynamic> json) => Exercicio(
    id: json['id'] as String,
    nome: json['nome'] as String,
    musculo: json['musculo'] as String,
    icone: json['icone'] as String,
    corGrupo: json['corGrupo'] as String,
    descricao: json['descricao'] as String,
    equipamento: json['equipamento'] as String?,
    personalizado: json['personalizado'] as bool?,
    imageUrl: json['imageUrl'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'musculo': musculo,
    'icone': icone,
    'corGrupo': corGrupo,
    'descricao': descricao,
    if (equipamento != null) 'equipamento': equipamento,
    if (personalizado != null) 'personalizado': personalizado,
    if (imageUrl != null) 'imageUrl': imageUrl,
  };
}

class Serie {
  final String id;
  final int numero;
  final double cargas;
  final int repeticoes;
  final bool concluida;

  const Serie({
    required this.id,
    required this.numero,
    required this.cargas,
    required this.repeticoes,
    this.concluida = false,
  });

  factory Serie.fromJson(Map<String, dynamic> json) => Serie(
    id: json['id'] as String,
    numero: json['numero'] as int,
    cargas: (json['cargas'] as num).toDouble(),
    repeticoes: json['repeticoes'] as int,
    concluida: json['concluida'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'numero': numero,
    'cargas': cargas,
    'repeticoes': repeticoes,
    'concluida': concluida,
  };
}

class ExercicioTreino {
  final String exercicioId;
  final List<Serie> series;
  final int descanso;

  const ExercicioTreino({
    required this.exercicioId,
    required this.series,
    required this.descanso,
  });

  factory ExercicioTreino.fromJson(Map<String, dynamic> json) => ExercicioTreino(
    exercicioId: json['exercicioId'] as String,
    series: (json['series'] as List).map((s) => Serie.fromJson(s as Map<String, dynamic>)).toList(),
    descanso: json['descanso'] as int,
  );

  Map<String, dynamic> toJson() => {
    'exercicioId': exercicioId,
    'series': series.map((s) => s.toJson()).toList(),
    'descanso': descanso,
  };
}

class Treino {
  final String id;
  final String nome;
  final String descricao;
  final List<String>? diaSemana;
  final List<ExercicioTreino> exercicios;
  final String criadoEm;

  const Treino({
    required this.id,
    required this.nome,
    required this.descricao,
    this.diaSemana,
    required this.exercicios,
    required this.criadoEm,
  });

  factory Treino.fromJson(Map<String, dynamic> json) => Treino(
    id: json['id'] as String,
    nome: json['nome'] as String,
    descricao: json['descricao'] as String,
    diaSemana: (json['diaSemana'] as List?)?.map((e) => e as String).toList(),
    exercicios: (json['exercicios'] as List)
        .map((e) => ExercicioTreino.fromJson(e as Map<String, dynamic>))
        .toList(),
    criadoEm: json['criadoEm'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'descricao': descricao,
    if (diaSemana != null) 'diaSemana': diaSemana,
    'exercicios': exercicios.map((e) => e.toJson()).toList(),
    'criadoEm': criadoEm,
  };
}

class TreinoCompleto {
  final Treino treino;
  final String dataExecucao;
  final int duracao;
  final List<TreinoExercicioExecucao> exercicios;

  const TreinoCompleto({
    required this.treino,
    required this.dataExecucao,
    required this.duracao,
    required this.exercicios,
  });

  factory TreinoCompleto.fromJson(Map<String, dynamic> json) => TreinoCompleto(
    treino: Treino.fromJson(json['treino'] as Map<String, dynamic>),
    dataExecucao: json['dataExecucao'] as String,
    duracao: json['duracao'] as int,
    exercicios: (json['exercicios'] as List)
        .map((e) => TreinoExercicioExecucao.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'treino': treino.toJson(),
    'dataExecucao': dataExecucao,
    'duracao': duracao,
    'exercicios': exercicios.map((e) => e.toJson()).toList(),
  };
}

class TreinoExercicioExecucao {
  final String exercicioId;
  final List<SerieResultado> series;

  const TreinoExercicioExecucao({
    required this.exercicioId,
    required this.series,
  });

  factory TreinoExercicioExecucao.fromJson(Map<String, dynamic> json) => TreinoExercicioExecucao(
    exercicioId: json['exercicioId'] as String,
    series: (json['series'] as List)
        .map((s) => SerieResultado.fromJson(s as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'exercicioId': exercicioId,
    'series': series.map((s) => s.toJson()).toList(),
  };
}

class SerieResultado {
  final double cargas;
  final int repeticoes;

  const SerieResultado({required this.cargas, required this.repeticoes});

  factory SerieResultado.fromJson(Map<String, dynamic> json) => SerieResultado(
    cargas: (json['cargas'] as num).toDouble(),
    repeticoes: json['repeticoes'] as int,
  );

  Map<String, dynamic> toJson() => {'cargas': cargas, 'repeticoes': repeticoes};
}

class SeriePreDefinida {
  final String exercicioId;
  final int series;
  final String repeticoes;
  final int descanso;

  const SeriePreDefinida({
    required this.exercicioId,
    required this.series,
    required this.repeticoes,
    required this.descanso,
  });

  factory SeriePreDefinida.fromJson(Map<String, dynamic> json) => SeriePreDefinida(
    exercicioId: json['exercicioId'] as String,
    series: json['series'] as int,
    repeticoes: json['repeticoes'] as String,
    descanso: json['descanso'] as int,
  );

  Map<String, dynamic> toJson() => {
    'exercicioId': exercicioId,
    'series': series,
    'repeticoes': repeticoes,
    'descanso': descanso,
  };
}

class DiaTreino {
  final String nome;
  final String diaDaSemana;
  final List<SeriePreDefinida> exercicios;

  const DiaTreino({
    required this.nome,
    required this.diaDaSemana,
    required this.exercicios,
  });

  factory DiaTreino.fromJson(Map<String, dynamic> json) => DiaTreino(
    nome: json['nome'] as String,
    diaDaSemana: json['diaDaSemana'] as String,
    exercicios: (json['exercicios'] as List)
        .map((e) => SeriePreDefinida.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'diaDaSemana': diaDaSemana,
    'exercicios': exercicios.map((e) => e.toJson()).toList(),
  };
}

class TreinoPreDefinido {
  final String id;
  final String nome;
  final String descricao;
  final String nivel;
  final int frequenciaSemanal;
  final int duracaoEstimada;
  final List<DiaTreino> dias;

  const TreinoPreDefinido({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.nivel,
    required this.frequenciaSemanal,
    required this.duracaoEstimada,
    required this.dias,
  });

  factory TreinoPreDefinido.fromJson(Map<String, dynamic> json) => TreinoPreDefinido(
    id: json['id'] as String,
    nome: json['nome'] as String,
    descricao: json['descricao'] as String,
    nivel: json['nivel'] as String,
    frequenciaSemanal: json['frequenciaSemanal'] as int,
    duracaoEstimada: json['duracaoEstimada'] as int,
    dias: (json['dias'] as List)
        .map((d) => DiaTreino.fromJson(d as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'descricao': descricao,
    'nivel': nivel,
    'frequenciaSemanal': frequenciaSemanal,
    'duracaoEstimada': duracaoEstimada,
    'dias': dias.map((d) => d.toJson()).toList(),
  };
}

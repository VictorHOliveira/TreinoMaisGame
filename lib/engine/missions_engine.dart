import 'package:treino_mais/models/missions.dart';
import 'package:treino_mais/models/gamification.dart';

const List<Map<String, dynamic>> _missoesDiariasConfig = [
  {
    'id': 'd1', 'tipo': 'diaria', 'fonte': 'treinoHoje',
    'titulo': 'Complete 1 treino', 'descricao': 'Finalize um treino hoje',
    'icone': '🏋️', 'metaMaxima': 1,
    'recompensa': {'pe': 50, 'moedas': 10},
  },
  {
    'id': 'd2', 'tipo': 'diaria', 'fonte': 'agua',
    'titulo': 'Beba 8 copos de água', 'descricao': 'Mantenha-se hidratado',
    'icone': '💧', 'metaMaxima': 8,
    'recompensa': {'pe': 20, 'moedas': 5},
  },
  {
    'id': 'd3', 'tipo': 'diaria', 'fonte': 'cardio',
    'titulo': 'Faça 30min de cardio', 'descricao': 'Registre pelo menos 30 minutos',
    'icone': '💓', 'metaMaxima': 30,
    'recompensa': {'pe': 30, 'moedas': 8},
  },
  {
    'id': 'd4', 'tipo': 'diaria', 'fonte': 'medida',
    'titulo': 'Registre uma medida', 'descricao': 'Acompanhe seu progresso',
    'icone': '📏', 'metaMaxima': 1,
    'recompensa': {'pe': 10, 'moedas': 3},
  },
];

const List<Map<String, dynamic>> _missoesSemanaisConfig = [
  {
    'id': 's1', 'tipo': 'semanal', 'fonte': 'treinoSemanal',
    'titulo': 'Treine {X} dias na semana', 'descricao': 'Mantenha a consistência',
    'icone': '🔥', 'metaMaxima': 5,
    'recompensa': {'pe': 200, 'moedas': 50},
  },
  {
    'id': 's2', 'tipo': 'semanal', 'fonte': 'volumeSemanal',
    'titulo': 'Acumule 10.000kg de volume', 'descricao': 'Volume total de todos os treinos',
    'icone': '🏋️', 'metaMaxima': 10000,
    'recompensa': {'pe': 300, 'moedas': 0},
  },
  {
    'id': 's3', 'tipo': 'semanal', 'fonte': 'cardioSemanal',
    'titulo': 'Faça 5h de cardio', 'descricao': '300 minutos no total',
    'icone': '💓', 'metaMaxima': 300,
    'recompensa': {'pe': 250, 'moedas': 40},
  },
  {
    'id': 's4', 'tipo': 'semanal', 'fonte': 'aguaSemanal',
    'titulo': 'Beba 50 copos de água', 'descricao': 'Hidratação é chave',
    'icone': '💧', 'metaMaxima': 50,
    'recompensa': {'pe': 150, 'moedas': 30},
  },
];

const Map<String, dynamic> bonusDiarioConfig = {
  'titulo': 'Todas as missões de hoje!',
  'descricao': 'Complete as 4 missões diárias para ganhar o bônus',
  'recompensa': {'pe': 100, 'moedas': 20},
};

Missao _criarMissao(Map<String, dynamic> config, {int? metaOverride}) {
  return Missao(
    configId: config['id'] as String,
    tipo: TipoMissao.values.firstWhere((e) => e.name == config['tipo']),
    fonte: FonteDados.fromString(config['fonte'] as String),
    titulo: config['titulo'] as String,
    descricao: config['descricao'] as String,
    icone: config['icone'] as String,
    progressoAtual: 0,
    progressoMaximo: metaOverride ?? config['metaMaxima'] as int,
    recompensa: MissaoRecompensa.fromJson(config['recompensa'] as Map<String, dynamic>),
  );
}

List<Missao> gerarMissoesDiarias() {
  return _missoesDiariasConfig.map((c) => _criarMissao(c)).toList();
}

List<Missao> gerarMissoesSemanais(int diasPorSemana) {
  return _missoesSemanaisConfig.map((config) {
    if (config['id'] == 's1') {
      return _criarMissao(config, metaOverride: diasPorSemana);
    }
    return _criarMissao(config);
  }).toList();
}

List<Missao> gerarMissoesPersonalizadas(int nivel, int diasPorSemana) {
  final treinosMeta = diasPorSemana * 2;
  final aguaMeta = diasPorSemana * 10;
  final cardioMeta = diasPorSemana * 30;

  final configs = <Map<String, dynamic>>[
    {
      'id': 'p1', 'tipo': 'personalizada', 'fonte': 'treinoSemanal',
      'titulo': 'Complete $treinosMeta treinos',
      'descricao': 'Seu bioma: $treinosMeta treinos no total',
      'icone': '🛡️', 'metaMaxima': treinosMeta,
      'recompensa': {'pe': 200, 'moedas': 50},
    },
    {
      'id': 'p2', 'tipo': 'personalizada', 'fonte': 'aguaSemanal',
      'titulo': 'Beba $aguaMeta copos',
      'descricao': 'Meta de hidratação do bioma',
      'icone': '💧', 'metaMaxima': aguaMeta,
      'recompensa': {'pe': 100, 'moedas': 30},
    },
    {
      'id': 'p3', 'tipo': 'personalizada', 'fonte': 'cardioSemanal',
      'titulo': 'Faça ${cardioMeta}min de cardio',
      'descricao': 'Meta de cardio do bioma',
      'icone': '💓', 'metaMaxima': cardioMeta,
      'recompensa': {'pe': 150, 'moedas': 40},
    },
  ];

  if (nivel >= 6) {
    configs.add({
      'id': 'p4', 'tipo': 'personalizada', 'fonte': 'treinoSemanal',
      'titulo': 'Complete ${treinosMeta + 2} treinos',
      'descricao': 'Desafio do Templo da Força',
      'icone': '🔥', 'metaMaxima': treinosMeta + 2,
      'recompensa': {'pe': 400, 'moedas': 100},
    });
  }

  return configs.map((c) {
    final meta = c['metaMaxima'] as int;
    return _criarMissao(c, metaOverride: meta);
  }).toList();
}

String obterHoje() => _formatarData(DateTime.now());

String obterSegundaFeira() {
  final now = DateTime.now();
  final day = now.weekday;
  final diff = now.day - (day - 1);
  final monday = DateTime(now.year, now.month, diff);
  return _formatarData(monday);
}

bool verificarResetDiario(String ultimaData) {
  if (ultimaData.isEmpty) return true;
  return ultimaData != obterHoje();
}

bool verificarResetSemanal(String ultimaData) {
  if (ultimaData.isEmpty) return true;
  return ultimaData != obterSegundaFeira();
}

List<Missao> calcularProgressoDiario(
  List<Missao> missoes, {
  required bool treinoFeitoHoje,
  required int coposAguaHoje,
  required int minutosCardioHoje,
  required bool medidaRegistradaHoje,
}) {
  return missoes.map((m) {
    if (m.recompensaReivindicada) return m;

    int progresso = m.progressoAtual;

    switch (m.fonte) {
      case FonteDados.treinoHoje:
        progresso = treinoFeitoHoje ? 1 : 0;
        break;
      case FonteDados.agua:
        progresso = coposAguaHoje;
        break;
      case FonteDados.cardio:
        progresso = minutosCardioHoje;
        break;
      case FonteDados.medida:
        progresso = medidaRegistradaHoje ? 1 : 0;
        break;
      default:
        break;
    }

    final clamped = progresso.clamp(0, m.progressoMaximo);
    return Missao(
      configId: m.configId,
      tipo: m.tipo,
      fonte: m.fonte,
      titulo: m.titulo,
      descricao: m.descricao,
      icone: m.icone,
      progressoAtual: clamped,
      progressoMaximo: m.progressoMaximo,
      concluida: clamped >= m.progressoMaximo,
      recompensaReivindicada: m.recompensaReivindicada,
      recompensa: m.recompensa,
    );
  }).toList();
}

List<Missao> calcularProgressoSemanal(
  List<Missao> missoes, {
  required int diasTreinadosSemana,
  required int volumeTotalSemana,
  required int minutosCardioSemana,
  required int coposAguaSemana,
}) {
  return missoes.map((m) {
    if (m.recompensaReivindicada) return m;

    int progresso = m.progressoAtual;

    switch (m.fonte) {
      case FonteDados.treinoSemanal:
        progresso = diasTreinadosSemana;
        break;
      case FonteDados.volumeSemanal:
        progresso = volumeTotalSemana;
        break;
      case FonteDados.cardioSemanal:
        progresso = minutosCardioSemana;
        break;
      case FonteDados.aguaSemanal:
        progresso = coposAguaSemana;
        break;
      default:
        break;
    }

    final clamped = progresso.clamp(0, m.progressoMaximo);
    return Missao(
      configId: m.configId,
      tipo: m.tipo,
      fonte: m.fonte,
      titulo: m.titulo,
      descricao: m.descricao,
      icone: m.icone,
      progressoAtual: clamped,
      progressoMaximo: m.progressoMaximo,
      concluida: clamped >= m.progressoMaximo,
      recompensaReivindicada: m.recompensaReivindicada,
      recompensa: m.recompensa,
    );
  }).toList();
}

bool verificarBonusDiario(List<Missao> missoes) {
  if (missoes.isEmpty) return false;
  return missoes.every((m) => m.concluida);
}

({int xp, int moedas}) reivindicarRecompensa(Missao missao, Personagem personagem) {
  if (!missao.concluida || missao.recompensaReivindicada) {
    return (xp: personagem.xp, moedas: personagem.moedas);
  }
  return (
    xp: personagem.xp + missao.recompensa.pe,
    moedas: personagem.moedas + missao.recompensa.moedas,
  );
}

int contarDiasTreinadosSemana(List<String> historicoDatas) {
  final segunda = obterSegundaFeira();
  final domingo = DateTime.now();
  final diffToSunday = 7 - domingo.weekday;
  final sunday = domingo.add(Duration(days: diffToSunday));
  final domingoStr = _formatarData(sunday);

  final diasUnicos = historicoDatas
      .map((d) => d.split('T')[0])
      .where((d) => d.compareTo(segunda) >= 0 && d.compareTo(domingoStr) <= 0)
      .toSet();

  return diasUnicos.length;
}

String _formatarData(DateTime d) {
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

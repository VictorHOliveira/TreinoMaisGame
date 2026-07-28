import 'package:treino_mais/models/treino.dart';

class DadosEvolucao {
  final List<String> labels;
  final List<double> cargas;
  final List<double> volume;

  const DadosEvolucao({
    required this.labels,
    required this.cargas,
    required this.volume,
  });
}

class DadosFrequencia {
  final List<String> labels;
  final List<int> treinos;

  const DadosFrequencia({
    required this.labels,
    required this.treinos,
  });
}

class ResumoPeriodo {
  final int totalTreinos;
  final int totalSeries;
  final int totalVolume;
  final double cargaMedia;
  final double treinosPorSemana;

  const ResumoPeriodo({
    required this.totalTreinos,
    required this.totalSeries,
    required this.totalVolume,
    required this.cargaMedia,
    required this.treinosPorSemana,
  });
}

DadosEvolucao calcularEvolucaoExercicio(
  List<TreinoCompleto> historico,
  String exercicioId,
) {
  final dados = <_EvolucaoEntry>[];

  for (final treino in historico) {
    final exercicio = treino.exercicios.where(
      (e) => e.exercicioId == exercicioId,
    );
    if (exercicio.isEmpty) continue;

    final ex = exercicio.first;
    var cargaMax = 0.0;
    var volume = 0.0;
    for (final s in ex.series) {
      if (s.cargas > cargaMax) cargaMax = s.cargas;
      volume += s.cargas * s.repeticoes;
    }

    final dt = DateTime.tryParse(treino.dataExecucao) ?? DateTime.now();
    final label = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';

    dados.add(_EvolucaoEntry(label: label, cargaMax: cargaMax, volume: volume));
  }

  return DadosEvolucao(
    labels: dados.map((d) => d.label).toList(),
    cargas: dados.map((d) => d.cargaMax).toList(),
    volume: dados.map((d) => d.volume).toList(),
  );
}

DadosFrequencia calcularFrequenciaSemanal(List<TreinoCompleto> historico) {
  final now = DateTime.now();
  final labels = <String>[];
  final treinos = <int>[];

  for (int i = 7; i >= 0; i--) {
    final data = now.subtract(Duration(days: i * 7));
    final inicioSemana = data.subtract(Duration(days: data.weekday - 1));
    final fimSemana = inicioSemana.add(const Duration(days: 6));

    final treinosNaSemana = historico.where((t) {
      final dt = DateTime.tryParse(t.dataExecucao);
      if (dt == null) return false;
      return dt.isAfter(inicioSemana.subtract(const Duration(days: 1))) &&
          dt.isBefore(fimSemana.add(const Duration(days: 1)));
    }).length;

    labels.add('${inicioSemana.day.toString().padLeft(2, '0')}/${inicioSemana.month.toString().padLeft(2, '0')}');
    treinos.add(treinosNaSemana);
  }

  return DadosFrequencia(labels: labels, treinos: treinos);
}

ResumoPeriodo calcularResumoPeriodo(
  List<TreinoCompleto> historico, {
  int dias = 30,
}) {
  final dataLimite = DateTime.now().subtract(Duration(days: dias));

  final filtrado = historico.where((t) {
    final dt = DateTime.tryParse(t.dataExecucao);
    return dt != null && dt.isAfter(dataLimite);
  }).toList();

  final totalTreinos = filtrado.length;
  var totalSeries = 0;
  var totalVolume = 0;
  final cargasList = <double>[];

  for (final t in filtrado) {
    for (final ex in t.exercicios) {
      totalSeries += ex.series.length;
      for (final s in ex.series) {
        totalVolume += (s.cargas * s.repeticoes).round();
        if (s.cargas > 0) cargasList.add(s.cargas);
      }
    }
  }

  final cargaMedia = cargasList.isNotEmpty
      ? cargasList.reduce((a, b) => a + b) / cargasList.length
      : 0.0;

  final treinosPorSemana = totalTreinos / (dias / 7);

  return ResumoPeriodo(
    totalTreinos: totalTreinos,
    totalSeries: totalSeries,
    totalVolume: totalVolume,
    cargaMedia: (cargaMedia * 10).roundToDouble() / 10,
    treinosPorSemana: (treinosPorSemana * 10).roundToDouble() / 10,
  );
}

int calcularVolumeTreino(TreinoCompleto treino) {
  var vol = 0;
  for (final ex in treino.exercicios) {
    for (final s in ex.series) {
      vol += (s.cargas * s.repeticoes).round();
    }
  }
  return vol;
}

List<String> listarExerciciosNoHistorico(List<TreinoCompleto> historico) {
  final ids = <String>{};
  for (final t in historico) {
    for (final ex in t.exercicios) {
      ids.add(ex.exercicioId);
    }
  }
  return ids.toList();
}

String inicioDaSemana() {
  final hoje = DateTime.now();
  final diff = hoje.weekday - 1;
  final segunda = hoje.subtract(Duration(days: diff));
  return '${segunda.year}-${segunda.month.toString().padLeft(2, '0')}-${segunda.day.toString().padLeft(2, '0')}';
}

class _EvolucaoEntry {
  final String label;
  final double cargaMax;
  final double volume;

  const _EvolucaoEntry({
    required this.label,
    required this.cargaMax,
    required this.volume,
  });
}

import 'package:treino_mais/models/treino.dart';

const List<TreinoPreDefinido> treinosPreDefinidos = [
  TreinoPreDefinido(
    id: 'push_pull_legs',
    nome: 'Push Pull Legs',
    descricao: 'Divisão clássica de 3 dias: empurrar, puxar e pernas. Ideal para iniciantes e intermediários que treinam 3x por semana.',
    nivel: 'iniciante',
    frequenciaSemanal: 3,
    duracaoEstimada: 60,
    dias: [
      DiaTreino(
        nome: 'Push (Empurrar)',
        diaDaSemana: 'Segunda',
        exercicios: [
          SeriePreDefinida(exercicioId: 'supino_reto', series: 4, repeticoes: '10-12', descanso: 90),
          SeriePreDefinida(exercicioId: 'supino_inclinado_halteres', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'desenvolvimento_ombro', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'elevacao_lateral', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'triceps_corda', series: 3, repeticoes: '12-15', descanso: 60),
        ],
      ),
      DiaTreino(
        nome: 'Pull (Puxar)',
        diaDaSemana: 'Quarta',
        exercicios: [
          SeriePreDefinida(exercicioId: 'puxada_frente', series: 4, repeticoes: '10-12', descanso: 90),
          SeriePreDefinida(exercicioId: 'remada_curvada', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'remada_unilateral', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'face_pull', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'rosca_direta', series: 3, repeticoes: '12-15', descanso: 60),
        ],
      ),
      DiaTreino(
        nome: 'Legs (Pernas)',
        diaDaSemana: 'Sexta',
        exercicios: [
          SeriePreDefinida(exercicioId: 'agachamento_livre', series: 4, repeticoes: '8-10', descanso: 120),
          SeriePreDefinida(exercicioId: 'leg_press', series: 3, repeticoes: '10-12', descanso: 90),
          SeriePreDefinida(exercicioId: 'cadeira_extensora', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'cadeira_flexora', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'panturrilha_em_pe', series: 4, repeticoes: '15-20', descanso: 45),
        ],
      ),
    ],
  ),
  TreinoPreDefinido(
    id: 'upper_lower',
    nome: 'Upper Lower',
    descricao: 'Divisão upper/lower de 4 dias. Treina cada grupo 2x por semana para máxima hipertrofia.',
    nivel: 'intermediario',
    frequenciaSemanal: 4,
    duracaoEstimada: 55,
    dias: [
      DiaTreino(
        nome: 'Upper A',
        diaDaSemana: 'Segunda',
        exercicios: [
          SeriePreDefinida(exercicioId: 'supino_reto', series: 4, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'puxada_frente', series: 4, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'desenvolvimento_ombro', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'remada_curvada', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'triceps_testa', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'rosca_marreta', series: 3, repeticoes: '12-15', descanso: 60),
        ],
      ),
      DiaTreino(
        nome: 'Lower A',
        diaDaSemana: 'Terça',
        exercicios: [
          SeriePreDefinida(exercicioId: 'agachamento_livre', series: 4, repeticoes: '6-8', descanso: 120),
          SeriePreDefinida(exercicioId: 'leg_press', series: 3, repeticoes: '10-12', descanso: 90),
          SeriePreDefinida(exercicioId: 'cadeira_flexora', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'stiff', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'panturrilha_em_pe', series: 4, repeticoes: '15-20', descanso: 45),
        ],
      ),
      DiaTreino(
        nome: 'Upper B',
        diaDaSemana: 'Quinta',
        exercicios: [
          SeriePreDefinida(exercicioId: 'supino_inclinado_halteres', series: 4, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'remada_unilateral', series: 4, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'elevacao_lateral', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'face_pull', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'triceps_corda', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'rosca_direta', series: 3, repeticoes: '12-15', descanso: 60),
        ],
      ),
      DiaTreino(
        nome: 'Lower B',
        diaDaSemana: 'Sexta',
        exercicios: [
          SeriePreDefinida(exercicioId: 'leg_press', series: 4, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'cadeira_extensora', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'stiff', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'cadeira_flexora', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'panturrilha_sentado', series: 4, repeticoes: '15-20', descanso: 45),
        ],
      ),
    ],
  ),
  TreinoPreDefinido(
    id: 'full_body_3x',
    nome: 'Full Body 3x',
    descricao: 'Treino corpo inteiro 3x por semana. Mais eficiente para iniciantes que buscam base geral de força.',
    nivel: 'iniciante',
    frequenciaSemanal: 3,
    duracaoEstimada: 50,
    dias: [
      DiaTreino(
        nome: 'Full Body A',
        diaDaSemana: 'Segunda',
        exercicios: [
          SeriePreDefinida(exercicioId: 'agachamento_livre', series: 3, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'supino_reto', series: 3, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'remada_curvada', series: 3, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'desenvolvimento_ombro', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'prancha', series: 3, repeticoes: '30-60s', descanso: 45),
        ],
      ),
      DiaTreino(
        nome: 'Full Body B',
        diaDaSemana: 'Quarta',
        exercicios: [
          SeriePreDefinida(exercicioId: 'leg_press', series: 3, repeticoes: '10-12', descanso: 90),
          SeriePreDefinida(exercicioId: 'supino_inclinado_halteres', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'puxada_frente', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'elevacao_lateral', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'prancha', series: 3, repeticoes: '30-60s', descanso: 45),
        ],
      ),
      DiaTreino(
        nome: 'Full Body C',
        diaDaSemana: 'Sexta',
        exercicios: [
          SeriePreDefinida(exercicioId: 'stiff', series: 3, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'supino_reto', series: 3, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'remada_unilateral', series: 3, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'triceps_corda', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'rosca_direta', series: 3, repeticoes: '12-15', descanso: 60),
        ],
      ),
    ],
  ),
  TreinoPreDefinido(
    id: 'bro_split',
    nome: 'Bro Split',
    descricao: 'Divisão clássica 5 dias, um grupo muscular por dia. Para intermediários/avançados com disponibilidade diária.',
    nivel: 'intermediario',
    frequenciaSemanal: 5,
    duracaoEstimada: 65,
    dias: [
      DiaTreino(
        nome: 'Peito',
        diaDaSemana: 'Segunda',
        exercicios: [
          SeriePreDefinida(exercicioId: 'supino_reto', series: 4, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'supino_inclinado_halteres', series: 4, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'crucifixo_maquinas', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'supino_fly', series: 3, repeticoes: '12-15', descanso: 60),
        ],
      ),
      DiaTreino(
        nome: 'Costas',
        diaDaSemana: 'Terça',
        exercicios: [
          SeriePreDefinida(exercicioId: 'puxada_frente', series: 4, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'remada_curvada', series: 4, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'remada_unilateral', series: 3, repeticoes: '10-12', descanso: 75),
          SeriePreDefinida(exercicioId: 'face_pull', series: 3, repeticoes: '12-15', descanso: 60),
        ],
      ),
      DiaTreino(
        nome: 'Pernas',
        diaDaSemana: 'Quarta',
        exercicios: [
          SeriePreDefinida(exercicioId: 'agachamento_livre', series: 4, repeticoes: '6-8', descanso: 120),
          SeriePreDefinida(exercicioId: 'leg_press', series: 3, repeticoes: '10-12', descanso: 90),
          SeriePreDefinida(exercicioId: 'cadeira_extensora', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'cadeira_flexora', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'panturrilha_em_pe', series: 4, repeticoes: '15-20', descanso: 45),
        ],
      ),
      DiaTreino(
        nome: 'Ombros',
        diaDaSemana: 'Quinta',
        exercicios: [
          SeriePreDefinida(exercicioId: 'desenvolvimento_ombro', series: 4, repeticoes: '8-10', descanso: 90),
          SeriePreDefinida(exercicioId: 'elevacao_lateral', series: 4, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'face_pull', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'elevacao_frontal', series: 3, repeticoes: '12-15', descanso: 60),
        ],
      ),
      DiaTreino(
        nome: 'Braços',
        diaDaSemana: 'Sexta',
        exercicios: [
          SeriePreDefinida(exercicioId: 'rosca_direta', series: 4, repeticoes: '10-12', descanso: 60),
          SeriePreDefinida(exercicioId: 'rosca_marreta', series: 3, repeticoes: '12-15', descanso: 60),
          SeriePreDefinida(exercicioId: 'triceps_corda', series: 4, repeticoes: '10-12', descanso: 60),
          SeriePreDefinida(exercicioId: 'triceps_testa', series: 3, repeticoes: '12-15', descanso: 60),
        ],
      ),
    ],
  ),
];

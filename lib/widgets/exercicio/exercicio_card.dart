import 'package:flutter/material.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/widgets/exercicio/exercicio_imagem.dart';

class ExercicioCard extends StatelessWidget {
  final Exercicio exercicio;
  final VoidCallback? onTap;
  final bool showMuscle;
  final bool showDescription;
  final bool showBadge;
  final Widget? trailing;

  const ExercicioCard({
    super.key,
    required this.exercicio,
    this.onTap,
    this.showMuscle = true,
    this.showDescription = false,
    this.showBadge = true,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final cor = AppColors.muscleColors[exercicio.musculo] ?? AppColors.primaria;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ExercicioImagem(
                imageUrl: exercicio.imageUrl,
                musculo: exercicio.musculo,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            exercicio.nome,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (showBadge && exercicio.personalizado == true)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaria.withAlpha(30),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Custom',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.primaria,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (showMuscle)
                      Text(
                        exercicio.musculo,
                        style: TextStyle(fontSize: 12, color: cor),
                      ),
                    if (showDescription && exercicio.descricao.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          exercicio.descricao,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    if (exercicio.equipamento != null &&
                        exercicio.equipamento!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Row(
                          children: [
                            Icon(
                              Icons.build,
                              size: 12,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              exercicio.equipamento!,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ] else
                Icon(
                  Icons.chevron_right,
                  color: AppColors.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

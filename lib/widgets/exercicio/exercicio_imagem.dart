import 'package:flutter/material.dart';
import 'package:treino_mais/app/theme.dart';

class ExercicioImagem extends StatelessWidget {
  final String? imageUrl;
  final String musculo;
  final double size;
  final double borderRadius;

  const ExercicioImagem({
    super.key,
    this.imageUrl,
    required this.musculo,
    this.size = 56,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final cor = AppColors.muscleColors[musculo] ?? AppColors.primaria;

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallback(cor),
        ),
      );
    }

    return _fallback(cor);
  }

  Widget _fallback(Color cor) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cor.withAlpha(30),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(Icons.fitness_center, color: cor, size: size * 0.4),
    );
  }
}

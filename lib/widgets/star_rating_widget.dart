import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Widget tampilan bintang rating (read-only).
class StarRatingDisplay extends StatelessWidget {
  final double rating;
  final int maxStars;
  final double size;
  final Color color;

  const StarRatingDisplay({
    super.key,
    required this.rating,
    this.maxStars = 5,
    this.size = 18,
    this.color = AppColors.starColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxStars, (i) {
        if (i < rating.floor()) {
          return Icon(Icons.star, size: size, color: color);
        } else if (i < rating) {
          return Icon(Icons.star_half, size: size, color: color);
        } else {
          return Icon(Icons.star_border, size: size, color: color);
        }
      }),
    );
  }
}

/// Widget input bintang rating (interaktif, 1–5).
class StarRatingInput extends StatelessWidget {
  final int rating;
  final ValueChanged<int> onChanged;
  final double size;

  const StarRatingInput({
    super.key,
    required this.rating,
    required this.onChanged,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final starValue = i + 1;
        return GestureDetector(
          onTap: () => onChanged(starValue),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              starValue <= rating ? Icons.star : Icons.star_border,
              size: size,
              color: AppColors.starColor,
            ),
          ),
        );
      }),
    );
  }
}

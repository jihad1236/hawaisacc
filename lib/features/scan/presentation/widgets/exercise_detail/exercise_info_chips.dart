import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'exercise_detail_colors.dart';

/// Small rounded label with an icon, e.g. "Beginner" or "Dumbbell".
class ExerciseInfoChip extends StatelessWidget {
  const ExerciseInfoChip({
    super.key,
    required this.label,
    required this.icon,
    this.color,
  });

  final String label;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = ExerciseDetailColors.of(context);
    final tint = color ?? ExerciseDetailColors.primary;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: c.isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15.sp, color: tint),
          SizedBox(width: 6.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: tint,
            ),
          ),
        ],
      ),
    );
  }
}

/// Wrapping row of category / difficulty / equipment chips.
class ExerciseInfoChips extends StatelessWidget {
  const ExerciseInfoChips({
    super.key,
    this.category = '',
    this.difficulty = '',
    this.equipment = '',
  });

  final String category;
  final String difficulty;
  final String equipment;

  static String _title(String value) {
    final v = value.trim();
    return v.isEmpty ? '' : v[0].toUpperCase() + v.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final c = ExerciseDetailColors.of(context);
    final cat = _title(category);
    final level = _title(difficulty);
    final eq = _title(equipment);
    if (cat.isEmpty && level.isEmpty && eq.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        if (cat.isNotEmpty)
          ExerciseInfoChip(
            label: cat,
            icon: cat.toLowerCase() == 'gym'
                ? Icons.fitness_center_rounded
                : Icons.home_rounded,
          ),
        if (level.isNotEmpty)
          ExerciseInfoChip(
            label: level,
            icon: Icons.bolt_rounded,
            color: c.difficultyColor(level),
          ),
        if (eq.isNotEmpty)
          ExerciseInfoChip(
            label: eq,
            icon: Icons.sports_gymnastics_rounded,
            color: const Color(0xFF7A5AF8),
          ),
      ],
    );
  }
}

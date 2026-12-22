import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'exercise_detail_colors.dart';
import 'exercise_section_card.dart';

/// Primary muscle (filled chip) followed by secondary muscles (outlined).
class ExerciseTargetMusclesCard extends StatelessWidget {
  const ExerciseTargetMusclesCard({
    super.key,
    required this.muscles,
    this.primary = '',
  });

  final List<String> muscles;
  final String primary;

  @override
  Widget build(BuildContext context) {
    final names = muscles.where((m) => m.trim().isNotEmpty).toList();
    if (names.isEmpty) return const SizedBox.shrink();

    final lead = primary.trim().isNotEmpty ? primary.trim() : names.first;
    final ordered = <String>[
      lead,
      ...names.where((m) => m.toLowerCase() != lead.toLowerCase()),
    ];

    return ExerciseSectionCard(
      title: 'Target Muscles',
      icon: Icons.accessibility_new_rounded,
      child: Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: [
          for (var i = 0; i < ordered.length; i++)
            _MuscleChip(label: ordered[i], isPrimary: i == 0),
        ],
      ),
    );
  }
}

class _MuscleChip extends StatelessWidget {
  const _MuscleChip({required this.label, required this.isPrimary});

  final String label;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final c = ExerciseDetailColors.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isPrimary ? ExerciseDetailColors.primary : c.cardAlt,
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(
          color: isPrimary ? ExerciseDetailColors.primary : c.border,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w700,
          color: isPrimary ? Colors.white : c.title,
        ),
      ),
    );
  }
}

import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'exercise_detail_colors.dart';
import 'exercise_section_card.dart';

/// Description paragraph plus numbered step-by-step instructions.
class ExerciseInstructionsCard extends StatelessWidget {
  const ExerciseInstructionsCard({
    super.key,
    required this.description,
    required this.steps,
  });

  final String description;
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final c = ExerciseDetailColors.of(context);
    final text = description.trim();
    // When the only step is the description itself, don't repeat it.
    final visibleSteps = steps.length == 1 && steps.first.trim() == text
        ? const <String>[]
        : steps;

    return Column(
      children: [
        if (text.isNotEmpty)
          ExerciseSectionCard(
            title: 'Description',
            icon: Icons.info_outline_rounded,
            child: Text(
              text,
              style: TextStyle(fontSize: 13.5.sp, height: 1.5, color: c.muted),
            ),
          ),
        if (text.isNotEmpty && visibleSteps.isNotEmpty) SizedBox(height: 14.h),
        if (visibleSteps.isNotEmpty)
          ExerciseSectionCard(
            title: 'Instructions',
            icon: Icons.format_list_numbered_rounded,
            child: Column(
              children: [
                for (var i = 0; i < visibleSteps.length; i++)
                  _StepRow(
                    number: i + 1,
                    text: visibleSteps[i],
                    isLast: i == visibleSteps.length - 1,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.text,
    required this.isLast,
  });

  final int number;
  final String text;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final c = ExerciseDetailColors.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26.r,
            height: 26.r,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w800,
                color: AppColors.accent,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 3.h),
              child: Text(
                text,
                style: TextStyle(fontSize: 13.5.sp, height: 1.45, color: c.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

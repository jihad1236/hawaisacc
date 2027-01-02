import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'exercise_detail_colors.dart';

/// Recommended sets / reps / rest / duration as equal-width stat tiles.
class ExerciseStatsRow extends StatelessWidget {
  const ExerciseStatsRow({
    super.key,
    this.sets = '',
    this.reps = '',
    this.rest = '',
    this.duration = '',
  });

  final String sets;
  final String reps;
  final String rest;
  final String duration;

  /// "60s" stays "60s"; a bare "60" becomes "60s".
  static String _restLabel(String value) {
    final v = value.trim();
    return RegExp(r'^\d+$').hasMatch(v) ? '${v}s' : v;
  }

  @override
  Widget build(BuildContext context) {
    final tiles = <_StatTile>[
      if (sets.trim().isNotEmpty)
        _StatTile(Icons.layers_rounded, sets.trim(), 'Sets'),
      if (reps.trim().isNotEmpty)
        _StatTile(Icons.repeat_rounded, reps.trim(), 'Reps'),
      if (rest.trim().isNotEmpty)
        _StatTile(Icons.timer_outlined, _restLabel(rest), 'Rest'),
      if (duration.trim().isNotEmpty)
        _StatTile(Icons.schedule_rounded, duration.trim(), 'Duration'),
    ];
    if (tiles.isEmpty) return const SizedBox.shrink();

    return Row(
      children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) SizedBox(width: 10.w),
          Expanded(child: tiles[i]),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.icon, this.value, this.label);

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = ExerciseDetailColors.of(context);

    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 6.w),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: c.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20.sp, color: AppColors.accent),
          SizedBox(height: 6.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
                color: c.title,
              ),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: c.muted,
            ),
          ),
        ],
      ),
    );
  }
}

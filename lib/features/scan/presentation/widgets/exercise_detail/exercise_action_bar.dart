import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'exercise_detail_colors.dart';

/// Bottom bar with "Save Workout" (outlined) and "Finish Workout" (filled).
class ExerciseActionBar extends StatelessWidget {
  const ExerciseActionBar({
    super.key,
    required this.isSaving,
    required this.isFinishing,
    required this.onSave,
    required this.onFinish,
  });

  final RxBool isSaving;
  final RxBool isFinishing;
  final VoidCallback onSave;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final c = ExerciseDetailColors.of(context);

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: Obx(
        () => Row(
          children: [
            Expanded(
              child: _ActionButton(
                label: 'Save Workout',
                icon: Icons.save_outlined,
                loading: isSaving.value,
                filled: false,
                onPressed: isSaving.value ? null : onSave,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _ActionButton(
                label: 'Finish Workout',
                icon: Icons.check_rounded,
                loading: isFinishing.value,
                filled: true,
                onPressed: isFinishing.value ? null : onFinish,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.loading,
    required this.filled,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool loading;
  final bool filled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? AppColors.onPrimary : AppColors.accent;
    final leading = loading
        ? SizedBox(
            width: 16.r,
            height: 16.r,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : Icon(icon, size: 18.sp, color: fg);
    final text = Text(
      label,
      style: TextStyle(
        fontSize: 13.5.sp,
        fontWeight: FontWeight.w700,
        color: fg,
      ),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(26.r),
    );

    return SizedBox(
      height: 50.h,
      child: filled
          ? ElevatedButton.icon(
              onPressed: onPressed,
              icon: leading,
              label: text,
              style: ElevatedButton.styleFrom(
                backgroundColor: ExerciseDetailColors.primary,
                disabledBackgroundColor:
                    ExerciseDetailColors.primary.withValues(alpha: 0.6),
                elevation: 0,
                shape: shape,
              ),
            )
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: leading,
              label: text,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                  color: ExerciseDetailColors.primary,
                  width: 1.4,
                ),
                shape: shape,
              ),
            ),
    );
  }
}

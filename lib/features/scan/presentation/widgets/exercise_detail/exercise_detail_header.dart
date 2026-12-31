import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'exercise_detail_colors.dart';

/// Top bar: back button, centered exercise title and a profile shortcut.
class ExerciseDetailHeader extends StatelessWidget {
  const ExerciseDetailHeader({
    super.key,
    required this.title,
    required this.onBack,
    required this.onProfile,
  });

  final String title;
  final VoidCallback onBack;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final c = ExerciseDetailColors.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
      child: Row(
        children: [
          _RoundIconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            iconColor: c.title,
            background: c.card,
            borderColor: c.border,
            onTap: onBack,
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Text(
                title.isNotEmpty ? title : 'Exercise Detail',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: c.title,
                  height: 1.2,
                ),
              ),
            ),
          ),
          _RoundIconButton(
            icon: Icons.person_rounded,
            iconColor: AppColors.accent,
            background: c.primarySoft,
            borderColor: Colors.transparent,
            onTap: onProfile,
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.iconColor,
    required this.background,
    required this.borderColor,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color background;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.r,
        height: 40.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: background,
          border: Border.all(color: borderColor),
        ),
        child: Icon(icon, size: 19.sp, color: iconColor),
      ),
    );
  }
}

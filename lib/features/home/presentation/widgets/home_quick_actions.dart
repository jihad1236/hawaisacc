import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/core/common/widgets/app_gradient_button.dart';
import 'package:hawiisaac/features/bottom_navigation/controllers/bottom_navigation_controller.dart';
import 'package:hawiisaac/features/home/presentation/screens/browse_workouts_screen.dart';
import 'package:hawiisaac/features/home/presentation/widgets/browse_workouts_widgets.dart';
import 'package:hawiisaac/features/progress/presentation/screens/progress_screen.dart';
import 'package:hawiisaac/features/scan/presentation/screens/scan_equipment_view.dart';

/// Renders the "Explore Your Fitness" action cards and "New to Fitness?" recommended card
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navyColor = isDark ? Colors.white : const Color(0xFF0B2253);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Explore Your Fitness',
          style: TextStyle(
            fontSize: 19.sp,
            fontWeight: FontWeight.w800,
            color: navyColor,
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(height: 12.h),
        _FitnessExploreCard(
          icon: Icons.qr_code_scanner_rounded,
          title: 'Scan Equipment',
          subtitle: 'Get AI workout suggestions',
          isDark: isDark,
          onTap: _navigateToScanner,
        ),
        SizedBox(height: 12.h),
        _FitnessExploreCard(
          icon: Icons.fitness_center_rounded,
          title: 'Browse Workouts',
          subtitle: 'Find your next workout',
          isDark: isDark,
          onTap: _navigateToWorkouts,
        ),
        SizedBox(height: 12.h),
        _FitnessExploreCard(
          icon: Icons.bar_chart_rounded,
          title: 'My Progress',
          subtitle: 'Track your workouts and celebrate your achievements.',
          isDark: isDark,
          onTap: _navigateToProgress,
        ),
        SizedBox(height: 16.h),
        _RecommendedPlansCard(
          isDark: isDark,
          onTap: _navigateToWorkoutPlans,
        ),
      ],
    );
  }

  void _navigateToScanner() {
    if (Get.isRegistered<BottomNavigationController>()) {
      Get.find<BottomNavigationController>().changeTab(2);
    } else {
      Get.to(() => const ScanEquipmentView());
    }
  }

  void _navigateToWorkouts() {
    if (Get.isRegistered<BottomNavigationController>()) {
      Get.find<BottomNavigationController>().changeTab(1);
    } else {
      Get.to(() => const BrowseWorkoutsScreen());
    }
  }

  void _navigateToProgress() {
    if (Get.isRegistered<BottomNavigationController>()) {
      Get.find<BottomNavigationController>().changeTab(3);
    } else {
      Get.to(() => const ProgressView());
    }
  }

  void _navigateToWorkoutPlans() {
    Get.to(() => const BrowseWorkoutsIntro());
  }
}

class _FitnessExploreCard extends StatelessWidget {
  const _FitnessExploreCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? const Color(0xFF131C2B) : const Color(0xFFEFF5FC);
    final borderColor =
        isDark ? const Color(0xFF23324B) : const Color(0xFFDCE8F8);
    final titleColor = isDark ? Colors.white : const Color(0xFF0B2253);
    final subtitleColor =
        isDark ? const Color(0xFF9FB0CA) : const Color(0xFF475B7D);

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: borderColor),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                  color: const Color(0xFF1074DC).withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Row(
            children: [
              SizedBox(
                width: 44.w,
                child: Icon(
                  icon,
                  color: const Color(0xFF1074DC),
                  size: 32.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16.5.sp,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: subtitleColor,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              Container(
                width: 34.w,
                height: 34.w,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E2D45)
                      : const Color(0xFFE0EEFC),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: const Color(0xFF1074DC),
                  size: 20.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecommendedPlansCard extends StatelessWidget {
  const _RecommendedPlansCard({required this.isDark, required this.onTap});

  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? const Color(0xFF131C2B) : const Color(0xFFEFF5FC);
    final borderColor =
        isDark ? const Color(0xFF23324B) : const Color(0xFFDCE8F8);
    final titleColor = isDark ? Colors.white : const Color(0xFF0B2253);
    final bodyColor =
        isDark ? const Color(0xFF9FB0CA) : const Color(0xFF475B7D);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: const Color(0xFF1074DC).withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -4.w,
            top: 0,
            child: Transform.rotate(
              angle: -0.25,
              child: Icon(
                Icons.fitness_center_rounded,
                size: 62.sp,
                color: const Color(0xFF1074DC).withValues(alpha: 0.16),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E2D45)
                      : const Color(0xFFDAEAFB),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: 14.sp,
                      color: const Color(0xFF1074DC),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Recommended',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1074DC),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'New to Fitness?',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                "Whether you're starting out at the gym or prefer exercising from home, we have a workout programme to help you get started, build confidence and work towards your fitness goals.",
                style: TextStyle(
                  fontSize: 13.sp,
                  color: bodyColor,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 16.h),
              AppGradientButton(
                text: 'EXPLORE WORKOUT PLANS',
                trailingIcon: Icons.arrow_forward_rounded,
                height: 48.h,
                fontSize: 13.5.sp,
                letterSpacing: 0.4,
                onTap: onTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

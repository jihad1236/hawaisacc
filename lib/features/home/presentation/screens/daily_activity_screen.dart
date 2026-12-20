import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/core/common/widgets/app_gradient_button.dart';
import 'package:hawiisaac/core/common/widgets/app_shimmer.dart';
import 'package:hawiisaac/features/bottom_navigation/controllers/bottom_navigation_controller.dart';
import 'package:hawiisaac/features/home/controller/daily_activity_controller.dart';
import 'package:hawiisaac/features/progress/model/progress_summary_model.dart';
import 'package:hawiisaac/routes/app_routes.dart';

class DailyActivityScreen extends StatelessWidget {
  const DailyActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DailyActivityController());
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0A0F1A) : const Color(0xFFF6F9FE);
    final navyColor = isDark ? Colors.white : const Color(0xFF0B2253);
    final mutedColor =
        isDark ? const Color(0xFF9FB0CA) : const Color(0xFF475B7D);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return _loadingSkeleton(isDark);
          }

          return RefreshIndicator(
            color: const Color(0xFF1074DC),
            onRefresh: controller.loadTodayActivity,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 32.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(navyColor, mutedColor, controller.dateDisplay, isDark),
                  SizedBox(height: 16.h),
                  _summaryCard(controller, isDark),
                  SizedBox(height: 20.h),
                  Text(
                    'Completed Workouts & Exercises',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: navyColor,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (controller.activities.isEmpty)
                    _emptyState(isDark, navyColor, mutedColor)
                  else
                    ...controller.activities.map(
                      (item) => _ActivityBreakdownCard(
                        item: item,
                        isDark: isDark,
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _header(
    Color navyColor,
    Color mutedColor,
    String dateDisplay,
    bool isDark,
  ) {
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => Get.back(),
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 20.sp,
                color: navyColor,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            Expanded(
              child: Text(
                'Daily Activity',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w800,
                  color: navyColor,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                if (Get.isRegistered<BottomNavigationController>()) {
                  Get.find<BottomNavigationController>().changeTab(4);
                  Get.back();
                } else {
                  Get.toNamed(AppRoute.getProfileScreen());
                }
              },
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? const Color(0xFF1E2D45)
                      : const Color(0xFFE0EEFC),
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: const Color(0xFF1074DC),
                  size: 22.sp,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          dateDisplay,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            color: mutedColor,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(DailyActivityController controller, bool isDark) {
    final cardColor = isDark ? const Color(0xFF131C2B) : const Color(0xFFEFF5FC);
    final borderColor =
        isDark ? const Color(0xFF23324B) : const Color(0xFFDCE8F8);
    final dividerColor =
        isDark ? const Color(0xFF2A3B58) : const Color(0xFFD0E0F4);
    final navyColor = isDark ? Colors.white : const Color(0xFF0B2253);
    final mutedColor =
        isDark ? const Color(0xFF9FB0CA) : const Color(0xFF475B7D);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _metricTile(
                Icons.local_fire_department_rounded,
                '${controller.caloriesBurned}',
                'Calories',
                navyColor,
                mutedColor,
              ),
            ),
            VerticalDivider(color: dividerColor, thickness: 1, width: 16.w),
            Expanded(
              child: _metricTile(
                Icons.access_time_rounded,
                '${controller.activeMinutes}',
                'Active mins',
                navyColor,
                mutedColor,
              ),
            ),
            VerticalDivider(color: dividerColor, thickness: 1, width: 16.w),
            Expanded(
              child: _metricTile(
                Icons.fitness_center_rounded,
                '${controller.workoutsCompleted}',
                'Workouts',
                navyColor,
                mutedColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricTile(
    IconData icon,
    String value,
    String label,
    Color valueColor,
    Color labelColor,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFF1074DC), size: 26.sp),
        SizedBox(height: 6.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: labelColor,
          ),
        ),
      ],
    );
  }

  Widget _emptyState(bool isDark, Color navyColor, Color mutedColor) {
    final cardColor = isDark ? const Color(0xFF131C2B) : const Color(0xFFEFF5FC);
    final borderColor =
        isDark ? const Color(0xFF23324B) : const Color(0xFFDCE8F8);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(22.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Icon(
            Icons.directions_run_rounded,
            size: 46.sp,
            color: const Color(0xFF1074DC),
          ),
          SizedBox(height: 10.h),
          Text(
            'No workouts logged today yet',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: navyColor,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'Complete a workout or log sets to see your exercise breakdown, muscle groups, and completion times here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.sp, color: mutedColor, height: 1.4),
          ),
          SizedBox(height: 16.h),
          AppGradientButton(
            text: 'BROWSE WORKOUTS',
            trailingIcon: Icons.arrow_forward_rounded,
            height: 46.h,
            onTap: () {
              Get.back();
              if (Get.isRegistered<BottomNavigationController>()) {
                Get.find<BottomNavigationController>().changeTab(1);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _loadingSkeleton(bool isDark) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          ShimmerBox(width: double.infinity, height: 110.h, radius: 20.r),
          SizedBox(height: 16.h),
          ShimmerBox(width: double.infinity, height: 160.h, radius: 18.r),
          SizedBox(height: 12.h),
          ShimmerBox(width: double.infinity, height: 160.h, radius: 18.r),
        ],
      ),
    );
  }
}

class _ActivityBreakdownCard extends StatelessWidget {
  const _ActivityBreakdownCard({
    required this.item,
    required this.isDark,
  });

  final DailyActivityItem item;
  final bool isDark;

  String _formatTime(String iso) {
    if (iso.isEmpty) return '';
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return '';
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $suffix';
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? const Color(0xFF131C2B) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF23324B) : const Color(0xFFDCE8F8);
    final navyColor = isDark ? Colors.white : const Color(0xFF0B2253);
    final mutedColor =
        isDark ? const Color(0xFF9FB0CA) : const Color(0xFF475B7D);
    final timeStr = _formatTime(item.completedAt);

    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: borderColor),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: const Color(0xFF1074DC).withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: SizedBox(
                  width: 58.w,
                  height: 58.w,
                  child: item.image.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: item.image,
                          fit: BoxFit.cover,
                          placeholder: (_, _) => Container(
                            color: const Color(0xFFE0EEFC),
                          ),
                          errorWidget: (_, _, _) => Container(
                            color: const Color(0xFFE0EEFC),
                            child: const Icon(
                              Icons.fitness_center_rounded,
                              color: Color(0xFF1074DC),
                            ),
                          ),
                        )
                      : Container(
                          color: const Color(0xFFE0EEFC),
                          child: const Icon(
                            Icons.fitness_center_rounded,
                            color: Color(0xFF1074DC),
                          ),
                        ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: navyColor,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      '${item.bodyRegionLabel} • ${item.totalSets} Sets • ${item.totalVolumeDisplay}',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: mutedColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (timeStr.isNotEmpty) ...[
                      SizedBox(height: 2.h),
                      Text(
                        'Completed at $timeStr • ${item.durationMinutes} mins • ${item.caloriesBurned} kcal',
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color: const Color(0xFF1074DC),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (item.muscleGroups.isNotEmpty) ...[
            SizedBox(height: 10.h),
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: item.muscleGroups
                  .map(
                    (m) => Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E2D45)
                            : const Color(0xFFE8F2FC),
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Text(
                        m,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1074DC),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (item.exercises.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Divider(
              color: isDark
                  ? const Color(0xFF23324B)
                  : const Color(0xFFE5EFFA),
              height: 1,
            ),
            SizedBox(height: 10.h),
            ...item.exercises.map(
              (ex) => Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ex.title,
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: navyColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    ...ex.sets.map(
                      (s) => Padding(
                        padding: EdgeInsets.only(left: 8.w, bottom: 2.h),
                        child: Text(
                          'Set ${s.setNumber}: ${s.reps} reps × ${s.weightKg == s.weightKg.roundToDouble() ? s.weightKg.toInt() : s.weightKg} kg',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: mutedColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

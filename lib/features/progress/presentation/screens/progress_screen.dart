import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/core/common/widgets/app_shimmer.dart';
import 'package:hawiisaac/features/bottom_navigation/controllers/bottom_navigation_controller.dart';
import 'package:hawiisaac/features/progress/controller/progress_controller.dart';
import 'package:hawiisaac/features/progress/model/progress_summary_model.dart';
import 'package:hawiisaac/features/progress/presentation/screens/workout_summary_screen.dart';
import 'package:hawiisaac/routes/app_routes.dart';

class ProgressView extends StatelessWidget {
  const ProgressView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProgressController());
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightSurface;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Obx(
          () => controller.isLoading.value
              ? _loadingSkeleton(context, isDark)
              : RefreshIndicator(
                  onRefresh: controller.refreshProgress,
                  color: AppColors.accent,
                  backgroundColor: isDark
                      ? AppColors.darkCard
                      : AppColors.lightBackground,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 120.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context, isDark),
                        SizedBox(height: 14.h),
                        _segmentedFilterTabs(controller, isDark),
                        SizedBox(height: 16.h),
                        _overallProgressCard(controller, isDark),
                        SizedBox(height: 14.h),
                        _weeklyActivityChartCard(controller, isDark),
                        SizedBox(height: 18.h),
                        _workoutHistorySection(context, controller, isDark),
                        SizedBox(height: 18.h),
                        _personalRecordsSection(controller, isDark),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    final navyColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor = isDark
        ? AppColors.darkTextMuted
        : AppColors.lightTextMuted;

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () {
                if (Get.key.currentState?.canPop() ?? false) {
                  Get.back();
                } else if (Get.isRegistered<BottomNavigationController>()) {
                  Get.find<BottomNavigationController>().changeTab(0);
                }
              },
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
                'My Progress',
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
                } else {
                  Get.toNamed(AppRoute.getProfileScreen());
                }
              },
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark ? AppColors.darkBorder : AppColors.primarySoft,
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: AppColors.accent,
                  size: 22.sp,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        Text(
          'Your fitness journey, tracked from day one.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.sp,
            color: mutedColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _loadingSkeleton(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: double.infinity, height: 44.h, radius: 24.r),
          SizedBox(height: 16.h),
          ShimmerBox(width: double.infinity, height: 120.h, radius: 20.r),
          SizedBox(height: 14.h),
          ShimmerBox(width: double.infinity, height: 210.h, radius: 20.r),
          SizedBox(height: 18.h),
          ...List.generate(
            3,
            (index) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: ShimmerBox(
                width: double.infinity,
                height: 82.h,
                radius: 18.r,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _segmentedFilterTabs(ProgressController controller, bool isDark) {
    final containerBg = isDark ? AppColors.darkCard : AppColors.lightPanel;
    final inactiveText = isDark
        ? AppColors.darkTextMuted
        : AppColors.lightBackground;

    return Obx(() {
      final selected = controller.selectedFilterIndex.value;
      return Container(
        padding: EdgeInsets.all(4.r),
        decoration: BoxDecoration(
          color: containerBg,
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: Row(
          children: controller.filterTabs.asMap().entries.map((entry) {
            final isSelected = entry.key == selected;
            final label = _displayFilterLabel(entry.value);
            return Expanded(
              child: GestureDetector(
                onTap: () => controller.onFilterSelected(entry.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryColor
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(26.r),
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: isSelected ? AppColors.onPrimary : inactiveText,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  String _displayFilterLabel(String raw) {
    switch (raw.toLowerCase()) {
      case 'today':
        return 'Daily';
      case '1w':
        return 'Weekly';
      case '1m':
        return 'Monthly';
      case '3m':
        return '3M';
      default:
        return raw;
    }
  }

  Widget _overallProgressCard(ProgressController controller, bool isDark) {
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightPanel;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightPanel;
    final dividerColor = AppColors.darkBorderStrong;
    final navyColor = AppColors.onPanel;
    final mutedColor = isDark
        ? AppColors.darkTextMuted
        : AppColors.onPanelMuted;

    return Obx(() {
      final summary = controller.progressSummary.value?.summary;
      final workoutsCount = summary != null
          ? summary.workoutsCount.toString()
          : (controller.statCards.isNotEmpty
                ? controller.statCards[0]['value'] ?? '0'
                : '0');
      final durationVal = summary != null
          ? _formatDuration(summary.totalDurationMinutes)
          : (controller.statCards.length > 1
                ? controller.statCards[1]['value'] ?? '0m'
                : '0m');
      final caloriesVal = summary != null
          ? _formatNumber(summary.caloriesBurned)
          : '0';
      final trainingDaysVal = controller.dailyBreakdown.isNotEmpty
          ? controller.dailyBreakdown
                .where((d) => d.workoutsCount > 0)
                .length
                .toString()
          : (controller.statCards.length > 3
                ? (controller.statCards[3]['value'] ?? '0').replaceAll('d', '')
                : '0');

      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Overall Progress',
              style: TextStyle(
                fontSize: 16.5.sp,
                fontWeight: FontWeight.w700,
                color: navyColor,
              ),
            ),
            SizedBox(height: 14.h),
            IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _overallStatItem(
                      icon: Icons.fitness_center_rounded,
                      value: workoutsCount,
                      label: 'Workouts\nCompleted',
                      navyColor: navyColor,
                      mutedColor: mutedColor,
                    ),
                  ),
                  VerticalDivider(
                    color: dividerColor,
                    thickness: 1,
                    width: 8.w,
                  ),
                  Expanded(
                    child: _overallStatItem(
                      icon: Icons.access_time_rounded,
                      value: durationVal,
                      label: 'Active\nMinutes',
                      navyColor: navyColor,
                      mutedColor: mutedColor,
                    ),
                  ),
                  VerticalDivider(
                    color: dividerColor,
                    thickness: 1,
                    width: 8.w,
                  ),
                  Expanded(
                    child: _overallStatItem(
                      icon: Icons.local_fire_department_rounded,
                      value: caloriesVal,
                      label: 'Calories\nBurned',
                      navyColor: navyColor,
                      mutedColor: mutedColor,
                    ),
                  ),
                  VerticalDivider(
                    color: dividerColor,
                    thickness: 1,
                    width: 8.w,
                  ),
                  Expanded(
                    child: _overallStatItem(
                      icon: Icons.calendar_month_rounded,
                      value: trainingDaysVal,
                      label: 'Training\nDays',
                      navyColor: navyColor,
                      mutedColor: mutedColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _overallStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color navyColor,
    required Color mutedColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primaryColor, size: 24.sp),
        SizedBox(height: 6.h),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: navyColor,
          ),
        ),
        SizedBox(height: 3.h),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 10.5.sp, color: mutedColor, height: 1.2),
        ),
      ],
    );
  }

  Widget _weeklyActivityChartCard(ProgressController controller, bool isDark) {
    final cardColor = isDark ? AppColors.darkCard : AppColors.white;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final navyColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor = isDark
        ? AppColors.darkTextMuted
        : AppColors.lightTextMuted;

    return Obx(() {
      final breakdown = controller.dailyBreakdown;
      final items = breakdown.isNotEmpty
          ? breakdown.take(7).toList()
          : const [
              DailyBreakdownItem(date: '', dayName: 'Mon', workoutsCount: 0),
              DailyBreakdownItem(date: '', dayName: 'Tue', workoutsCount: 0),
              DailyBreakdownItem(date: '', dayName: 'Wed', workoutsCount: 0),
              DailyBreakdownItem(date: '', dayName: 'Thu', workoutsCount: 0),
              DailyBreakdownItem(date: '', dayName: 'Fri', workoutsCount: 0),
              DailyBreakdownItem(date: '', dayName: 'Sat', workoutsCount: 0),
              DailyBreakdownItem(date: '', dayName: 'Sun', workoutsCount: 0),
            ];

      final maxCount = items
          .map((e) => e.workoutsCount)
          .fold<int>(4, (prev, el) => el > prev ? el : prev);

      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weekly Activity',
              style: TextStyle(
                fontSize: 16.5.sp,
                fontWeight: FontWeight.w700,
                color: navyColor,
              ),
            ),
            SizedBox(height: 14.h),
            SizedBox(
              height: 152.h,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: items.map((item) {
                  final count = item.workoutsCount;
                  final ratio = maxCount > 0 ? (count / maxCount) : 0.0;
                  final barHeight = count == 0
                      ? 6.h
                      : (20.h + ratio * 70.h).clamp(16.h, 90.h);
                  final shortDay = item.dayName.length >= 3
                      ? item.dayName.substring(0, 3)
                      : item.dayName;

                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: navyColor,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Container(
                          width: 24.w,
                          height: barHeight,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(6.r),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: count == 0
                                  ? [
                                      AppColors.primaryColor.withValues(
                                        alpha: 0.2,
                                      ),
                                      AppColors.primaryColor.withValues(
                                        alpha: 0.12,
                                      ),
                                    ]
                                  : const [
                                      AppColors.primaryLight,
                                      AppColors.primaryColor,
                                    ],
                            ),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          shortDay,
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w500,
                            color: mutedColor,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _workoutHistorySection(
    BuildContext context,
    ProgressController controller,
    bool isDark,
  ) {
    final cardColor = isDark ? AppColors.darkCard : AppColors.white;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final navyColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor = isDark
        ? AppColors.darkTextMuted
        : AppColors.lightTextMuted;

    return Obx(() {
      final summary = controller.progressSummary.value;
      final activities = summary?.activities ?? const <DailyActivityItem>[];
      final sessions = controller.summarySessions;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Workout History',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: navyColor,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _showAllHistorySheet(context, activities, isDark),
                child: Text(
                  'View All →',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          if (activities.isEmpty && sessions.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 22.h, horizontal: 16.w),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: borderColor),
              ),
              child: Text(
                'No workout sessions logged in this period yet.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.sp, color: mutedColor),
              ),
            )
          else if (activities.isNotEmpty)
            ...activities
                .take(5)
                .map(
                  (a) => _buildActivityHistoryTile(
                    a,
                    cardColor,
                    borderColor,
                    navyColor,
                    mutedColor,
                    isDark,
                  ),
                )
          else
            ...sessions.take(5).map((s) {
              final durationMin = (s.durationSeconds / 60).round();
              final volumeText = s.totalVolumeDisplay.isNotEmpty
                  ? s.totalVolumeDisplay
                  : '${s.totalVolume.toStringAsFixed(0)} kg';

              return Container(
                margin: EdgeInsets.only(bottom: 10.h),
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 72.w,
                      height: 58.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        color: AppColors.primaryColor.withValues(alpha: 0.14),
                      ),
                      child: Icon(
                        Icons.fitness_center_rounded,
                        color: AppColors.accent,
                        size: 26.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.title.isNotEmpty ? s.title : 'Workout Session',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: navyColor,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            s.workoutDay.isNotEmpty
                                ? '${s.workoutDay} • ${s.totalSets} Sets'
                                : '${s.totalSets} Sets',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: mutedColor,
                            ),
                          ),
                          SizedBox(height: 5.h),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 13.sp,
                                color: AppColors.accent,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                '$durationMin mins',
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: mutedColor,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Icon(
                                Icons.monitor_weight_outlined,
                                size: 13.sp,
                                color: AppColors.accent,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                volumeText,
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  color: mutedColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark
                            ? AppColors.darkBorder
                            : AppColors.primarySoft,
                      ),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.accent,
                        size: 18.sp,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      );
    });
  }

  Widget _buildActivityHistoryTile(
    DailyActivityItem a,
    Color cardColor,
    Color borderColor,
    Color navyColor,
    Color mutedColor,
    bool isDark,
  ) {
    final volumeText = a.totalVolumeDisplay.isNotEmpty
        ? a.totalVolumeDisplay
        : '${a.totalVolumeKg.toStringAsFixed(0)} kg';
    final dateStr = _formatActivityDate(a.completedAt);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openWorkoutSummary(a),
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: SizedBox(
                width: 72.w,
                height: 58.h,
                child: a.image.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: a.image,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => Container(
                          color: AppColors.primaryColor.withValues(alpha: 0.14),
                        ),
                        errorWidget: (_, _, _) => Container(
                          color: AppColors.primaryColor.withValues(alpha: 0.14),
                          child: Icon(
                            Icons.fitness_center_rounded,
                            color: AppColors.accent,
                            size: 26.sp,
                          ),
                        ),
                      )
                    : Container(
                        color: AppColors.primaryColor.withValues(alpha: 0.14),
                        child: Icon(
                          Icons.fitness_center_rounded,
                          color: AppColors.accent,
                          size: 26.sp,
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
                    a.title.isNotEmpty ? a.title : 'Workout Session',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: navyColor,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '${a.bodyRegionLabel} • ${a.totalSets} Sets • ${a.totalReps} Reps',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.sp, color: mutedColor),
                  ),
                  SizedBox(height: 5.h),
                  Row(
                    children: [
                      if (dateStr.isNotEmpty) ...[
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 12.sp,
                          color: AppColors.accent,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          dateStr,
                          style: TextStyle(fontSize: 11.sp, color: mutedColor),
                        ),
                        SizedBox(width: 10.w),
                      ],
                      Icon(
                        Icons.access_time_rounded,
                        size: 12.5.sp,
                        color: AppColors.accent,
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        '${a.durationMinutes} mins',
                        style: TextStyle(fontSize: 11.sp, color: mutedColor),
                      ),
                      SizedBox(width: 10.w),
                      Icon(
                        Icons.monitor_weight_outlined,
                        size: 12.5.sp,
                        color: AppColors.accent,
                      ),
                      SizedBox(width: 3.w),
                      Flexible(
                        child: Text(
                          volumeText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.sp, color: mutedColor),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              width: 32.w,
              height: 32.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? AppColors.darkBorder : AppColors.primaryColor,
              ),
              child: Icon(
                Icons.chevron_right_rounded,
                color: AppColors.accent,
                size: 18.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openWorkoutSummary(DailyActivityItem a) {
    var seconds = 0;
    if (Get.isRegistered<ProgressController>()) {
      for (final s in Get.find<ProgressController>().summarySessions) {
        if (s.sessionId == a.id) {
          seconds = s.durationSeconds;
          break;
        }
      }
    }
    Get.to(() => WorkoutSummaryScreen(activity: a, durationSeconds: seconds));
  }

  void _showAllHistorySheet(
    BuildContext context,
    List<DailyActivityItem> activities,
    bool isDark,
  ) {
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightSurface;
    final cardColor = isDark ? AppColors.darkCard : AppColors.primaryColor;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final navyColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor = isDark
        ? AppColors.darkTextMuted
        : AppColors.lightTextMuted;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.92,
        builder: (_, scrollController) => Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: mutedColor.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'All Workout History',
                style: TextStyle(
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w800,
                  color: navyColor,
                ),
              ),
              SizedBox(height: 12.h),
              Expanded(
                child: activities.isEmpty
                    ? Center(
                        child: Text(
                          'No workout sessions logged yet.',
                          style: TextStyle(color: mutedColor, fontSize: 13.sp),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: activities.length,
                        itemBuilder: (_, idx) => _buildActivityHistoryTile(
                          activities[idx],
                          cardColor,
                          borderColor,
                          navyColor,
                          mutedColor,
                          isDark,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatActivityDate(String iso) {
    if (iso.isEmpty) return '';
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return '';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  Widget _personalRecordsSection(ProgressController controller, bool isDark) {
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final navyColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor = isDark
        ? AppColors.darkTextMuted
        : AppColors.lightTextMuted;

    return Obx(() {
      final prs = controller.personalRecords;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.emoji_events_rounded,
                color: AppColors.accent,
                size: 20.sp,
              ),
              SizedBox(width: 6.w),
              Text(
                'Personal Records',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: navyColor,
                ),
              ),
              const Spacer(),
              Text(
                'View All →',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          if (prs.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: borderColor),
              ),
              child: Text(
                'No personal records yet. Log workouts to record PRs!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.sp, color: mutedColor),
              ),
            )
          else
            Row(
              children: prs.take(2).toList().asMap().entries.map((entry) {
                final pb = entry.value;
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(
                      right: entry.key == 0 && prs.length > 1 ? 10.w : 0,
                    ),
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.fitness_center_rounded,
                          color: AppColors.accent,
                          size: 26.sp,
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pb.title.isNotEmpty ? pb.title : 'Max Weight',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: navyColor,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                pb.weightDisplay.isNotEmpty
                                    ? pb.weightDisplay
                                    : '${pb.weightKg.toStringAsFixed(0)} kg',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w800,
                                  color: navyColor,
                                ),
                              ),
                              Text(
                                '(${pb.exerciseName})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: mutedColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      );
    });
  }

  String _formatDuration(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final hours = minutes / 60;
    return '${hours.toStringAsFixed(1)}h';
  }

  String _formatNumber(int value) {
    final s = value.toString();
    if (s.length <= 3) return s;
    return s.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}

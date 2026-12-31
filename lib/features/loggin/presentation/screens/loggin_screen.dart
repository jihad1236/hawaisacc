import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/core/common/widgets/app_gradient_button.dart';
import 'package:hawiisaac/core/common/widgets/app_shimmer.dart';
import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:hawiisaac/features/bottom_navigation/controllers/bottom_navigation_controller.dart';
import 'package:hawiisaac/features/loggin/controller/logging_controller.dart';
import 'package:hawiisaac/routes/app_routes.dart';

class LoggingView extends StatefulWidget {
  const LoggingView({super.key});

  @override
  State<LoggingView> createState() => _LoggingViewState();
}

class _LoggingViewState extends State<LoggingView> {
  late final LoggingController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<LoggingController>()
        ? Get.find<LoggingController>()
        : Get.put(LoggingController());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightSurface;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: _buildAppBar(context, controller, isDark),
      body: Obx(() {
        if (controller.isLoading.value) {
          return _buildLoadingSkeleton(isDark);
        }

        if (!controller.hasActiveSession.value ||
            controller.exercises.isEmpty) {
          return _buildEmptyState(context, controller, isDark);
        }

        return RefreshIndicator(
          color: AppColors.accent,
          backgroundColor: isDark ? AppColors.darkCard : AppColors.lightBackground,
          onRefresh: () => controller.loadActiveSession(showLoading: false),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(bottom: 130.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 14.h),
                  ...controller.exercises.asMap().entries.map((entry) {
                    final index = entry.key;
                    final exercise = entry.value;
                    return Padding(
                      padding: EdgeInsets.only(bottom: 18.h),
                      child: _buildDynamicExerciseCard(
                        context,
                        controller,
                        exercise,
                        exerciseIndex: index,
                        isDark: isDark,
                      ),
                    );
                  }),
                  SizedBox(height: 10.h),
                  _finishWorkoutButton(controller),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  // ─── Loading Skeleton ─────────────────────────────────────────────

  Widget _buildLoadingSkeleton(bool isDark) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        left: 20.w,
        right: 20.w,
        top: 18.h,
        bottom: 130.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _loggingSkeletonCard(isDark, showDuration: true),
          SizedBox(height: 24.h),
          _loggingSkeletonCard(isDark),
          SizedBox(height: 24.h),
          _loggingSkeletonCard(isDark),
        ],
      ),
    );
  }

  Widget _loggingSkeletonCard(bool isDark, {bool showDuration = false}) {
    final cardColor = isDark ? AppColors.darkSurface : AppColors.lightBackground;
    final borderColor = isDark
        ? AppColors.darkSurfaceAlt
        : AppColors.lightBorder;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: 180.w, height: 22.h, radius: 6.r),
          SizedBox(height: 8.h),
          ShimmerBox(width: 128.w, height: 14.h, radius: 5.r),
          SizedBox(height: 18.h),
          if (showDuration) ...[
            ShimmerBox(width: double.infinity, height: 164.h, radius: 14.r),
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(
                  child: ShimmerBox(height: 46.h, radius: 12.r),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: ShimmerBox(height: 46.h, radius: 12.r),
                ),
              ],
            ),
          ] else ...[
            Row(
              children: [
                ShimmerBox(width: 42.w, height: 14.h, radius: 4.r),
                SizedBox(width: 20.w),
                Expanded(
                  child: ShimmerBox(height: 14.h, radius: 4.r),
                ),
                SizedBox(width: 20.w),
                Expanded(
                  child: ShimmerBox(height: 14.h, radius: 4.r),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            ...List.generate(
              3,
              (index) => Padding(
                padding: EdgeInsets.only(bottom: index == 2 ? 0 : 10.h),
                child: Row(
                  children: [
                    ShimmerBox(width: 34.w, height: 34.w, radius: 17.r),
                    SizedBox(width: 18.w),
                    Expanded(
                      child: ShimmerBox(height: 42.h, radius: 10.r),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ShimmerBox(height: 42.h, radius: 10.r),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 14.h),
            ShimmerBox(width: double.infinity, height: 46.h, radius: 12.r),
          ],
          SizedBox(height: 14.h),
          ShimmerBox(width: double.infinity, height: 72.h, radius: 12.r),
        ],
      ),
    );
  }

  // ─── Empty State ───────────────────────────────────────────────────

  Widget _buildEmptyState(
    BuildContext context,
    LoggingController controller,
    bool isDark,
  ) {
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    return RefreshIndicator(
      color: AppColors.accent,
      backgroundColor: isDark ? AppColors.darkSurfaceAlt : AppColors.lightBackground,
      onRefresh: () => controller.loadActiveSession(showLoading: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 40.h),
        children: [
          SizedBox(height: 60.h),
          Center(
            child: Container(
              width: 90.w,
              height: 90.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryColor.withValues(alpha: 0.12),
              ),
              child: Icon(
                Icons.fitness_center_rounded,
                size: 44.sp,
                color: AppColors.accent,
              ),
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            controller.emptyMessage.value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              color: textColor,
              height: 1.3,
            ),
          ),
          SizedBox(height: 36.h),
          AppGradientButton(
            text: 'Scan Equipment',
            leadingIcon: Icons.qr_code_scanner_rounded,
            height: 52.h,
            onTap: () {
              if (Get.isRegistered<BottomNavigationController>()) {
                Get.find<BottomNavigationController>().changeTab(1);
              } else {
                Get.toNamed(AppRoute.getEquipmentView());
              }
            },
          ),
          SizedBox(height: 12.h),
          AppGradientButton(
            text: 'Refresh Session',
            leadingIcon: Icons.refresh_rounded,
            height: 50.h,
            backgroundColor: isDark
                ? AppColors.darkBorder
                : AppColors.primarySoft,
            textColor: AppColors.accent,
            showShadow: false,
            onTap: () => controller.loadActiveSession(),
          ),
        ],
      ),
    );
  }

  // ─── Fixed Top AppBar (Figma Node 25:7221) ─────────────────────────

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    LoggingController controller,
    bool isDark,
  ) {
    final canPop = Navigator.canPop(context);
    final navyColor = isDark ? AppColors.darkText : AppColors.lightText;
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightSurface;

    return AppBar(
      backgroundColor: bgColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      toolbarHeight: 56.h,
      leading: IconButton(
        onPressed: () {
          if (canPop) {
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
      ),
      title: Text(
        'Log Your Sets',
        style: TextStyle(
          fontSize: 21.sp,
          fontWeight: FontWeight.w800,
          color: navyColor,
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: 16.w),
          child: Center(child: _timerBadge(controller, isDark)),
        ),
      ],
    );
  }

  Widget _timerBadge(LoggingController controller, bool isDark) {
    return Obx(
      () => Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBorder : AppColors.primarySoft,
          borderRadius: BorderRadius.circular(80.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.access_time_rounded,
              size: 14.sp,
              color: AppColors.accent,
            ),
            SizedBox(width: 6.w),
            Text(
              controller.formattedTime,
              style: TextStyle(
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Dynamic Exercise Card Dispatcher ──────────────────────────────

  Widget _buildDynamicExerciseCard(
    BuildContext context,
    LoggingController controller,
    ActiveExerciseState exercise, {
    required int exerciseIndex,
    required bool isDark,
  }) {
    switch (exercise.logType) {
      case 'strength':
        return _buildStrengthCard(context, controller, exercise, isDark);
      case 'bodyweight':
        return _buildBodyweightCard(context, controller, exercise, isDark);
      case 'cardio':
        return _buildCardioCard(context, controller, exercise, isDark);
      case 'duration':
        return _buildDurationCard(context, controller, exercise, isDark);
      default:
        return _buildStrengthCard(context, controller, exercise, isDark);
    }
  }

  // ─── 1. Strength Exercise Card ──────────────────────────────────────

  Widget _buildStrengthCard(
    BuildContext context,
    LoggingController controller,
    ActiveExerciseState exercise,
    bool isDark,
  ) {
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightBackground;
    final borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final titleColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subtextColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: AppColors.primaryColor.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exercise.title,
            style: TextStyle(
              fontSize: 18.5.sp,
              fontWeight: FontWeight.w800,
              color: titleColor,
            ),
          ),
          if (exercise.muscles.isNotEmpty ||
              exercise.categoryName.isNotEmpty) ...[
            SizedBox(height: 3.h),
            Text(
              [
                if (exercise.categoryName.isNotEmpty) exercise.categoryName,
                ...exercise.muscles,
              ].join(' • '),
              style: TextStyle(fontSize: 12.sp, color: subtextColor),
            ),
          ],
          SizedBox(height: 14.h),
          _setTableHeader(showKg: true, isDark: isDark),
          SizedBox(height: 10.h),
          _setList(context, controller, exercise, showKg: true),
          SizedBox(height: 12.h),
          AppGradientButton(
            text: 'Add Set',
            leadingIcon: Icons.add_rounded,
            iconSize: 20.sp,
            height: 46.h,
            backgroundColor: isDark
                ? AppColors.darkBorder
                : AppColors.primarySoft,
            textColor: AppColors.accent,
            showShadow: false,
            onTap: () => controller.addSet(exercise),
          ),
          SizedBox(height: 14.h),
          _noteField(exercise, controller, isDark),
        ],
      ),
    );
  }

  // ─── 2. Bodyweight Exercise Card ───────────────────────────────────

  Widget _buildBodyweightCard(
    BuildContext context,
    LoggingController controller,
    ActiveExerciseState exercise,
    bool isDark,
  ) {
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightBackground;
    final borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final titleColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subtextColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: AppColors.primaryColor.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exercise.title,
            style: TextStyle(
              fontSize: 18.5.sp,
              fontWeight: FontWeight.w800,
              color: titleColor,
            ),
          ),
          if (exercise.muscles.isNotEmpty) ...[
            SizedBox(height: 3.h),
            Text(
              exercise.muscles.join(' • '),
              style: TextStyle(fontSize: 12.sp, color: subtextColor),
            ),
          ],
          SizedBox(height: 14.h),
          _setTableHeader(showKg: false, isDark: isDark),
          SizedBox(height: 10.h),
          _setList(context, controller, exercise, showKg: false),
          SizedBox(height: 12.h),
          AppGradientButton(
            text: 'Add Set',
            leadingIcon: Icons.add_rounded,
            iconSize: 20.sp,
            height: 46.h,
            backgroundColor: isDark
                ? AppColors.darkBorder
                : AppColors.primarySoft,
            textColor: AppColors.accent,
            showShadow: false,
            onTap: () => controller.addSet(exercise),
          ),
          SizedBox(height: 14.h),
          _noteField(exercise, controller, isDark),
        ],
      ),
    );
  }

  // ─── 3. Cardio Exercise Card ───────────────────────────────────────

  Widget _buildCardioCard(
    BuildContext context,
    LoggingController controller,
    ActiveExerciseState exercise,
    bool isDark,
  ) {
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightBackground;
    final borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final titleColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subtextColor =
        isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: AppColors.primaryColor.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exercise.title,
            style: TextStyle(
              fontSize: 18.5.sp,
              fontWeight: FontWeight.w800,
              color: titleColor,
            ),
          ),
          if (exercise.muscles.isNotEmpty) ...[
            SizedBox(height: 3.h),
            Text(
              exercise.muscles.join(' • '),
              style: TextStyle(fontSize: 12.sp, color: subtextColor),
            ),
          ],
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _cardioField(
                  context,
                  label: 'Time',
                  icon: Icons.timer_outlined,
                  controller: exercise.timeController,
                  hintText: '10 min',
                  isDark: isDark,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _cardioField(
                  context,
                  label: 'Distance',
                  icon: Icons.place_outlined,
                  controller: exercise.distanceController,
                  hintText: '4 km',
                  isDark: isDark,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _cardioField(
                  context,
                  label: 'Speed',
                  icon: Icons.speed_outlined,
                  controller: exercise.speedController,
                  hintText: '24 km/h',
                  isDark: isDark,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(child: _inclineField(context, exercise, isDark)),
            ],
          ),
          SizedBox(height: 14.h),
          Obx(
            () => AppGradientButton(
              text: exercise.isCardioSaving.value ? 'Saving...' : 'Save Metrics',
              leadingIcon: Icons.check_rounded,
              height: 46.h,
              isLoading: exercise.isCardioSaving.value,
              backgroundColor: isDark
                  ? AppColors.darkBorder
                  : AppColors.primarySoft,
              textColor: AppColors.accent,
              showShadow: false,
              onTap: () => controller.saveCardioMetrics(exercise),
            ),
          ),
          SizedBox(height: 14.h),
          _noteField(exercise, controller, isDark),
        ],
      ),
    );
  }

  // ─── 4. Duration Exercise Card (Stopwatch / Hold) ───────────────────

  Widget _buildDurationCard(
    BuildContext context,
    LoggingController controller,
    ActiveExerciseState exercise,
    bool isDark,
  ) {
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightBackground;
    final innerBg = isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurface;
    final borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final titleColor = isDark ? AppColors.darkText : AppColors.lightText;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: borderColor),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: AppColors.primaryColor.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exercise.title,
            style: TextStyle(
              fontSize: 18.5.sp,
              fontWeight: FontWeight.w800,
              color: titleColor,
            ),
          ),
          SizedBox(height: 14.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 22.h, horizontal: 20.w),
            decoration: BoxDecoration(
              color: innerBg,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                Obx(
                  () => Icon(
                    exercise.isDone.value
                        ? Icons.check_circle_rounded
                        : Icons.hourglass_bottom_rounded,
                    size: 36.sp,
                    color: exercise.isDone.value
                        ? AppColors.success
                        : AppColors.accent,
                  ),
                ),
                SizedBox(height: 10.h),
                Obx(
                  () => Text(
                    exercise.isDone.value
                        ? 'Completed'
                        : _formatDuration(exercise.durationSeconds.value),
                    style: TextStyle(
                      fontSize: exercise.isDone.value ? 26.sp : 32.sp,
                      fontWeight: FontWeight.w800,
                      color: titleColor,
                    ),
                  ),
                ),
                SizedBox(height: 6.h),
                Obx(
                  () => Text(
                    exercise.isDone.value
                        ? 'Great work — hold completed'
                        : 'Target: ${_formatDuration(exercise.targetDurationSeconds)}',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.lightTextMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          Obx(
            () => Row(
              children: [
                Expanded(
                  child: AppGradientButton(
                    text: exercise.isTimerRunning.value ? 'Pause' : 'Start',
                    leadingIcon: exercise.isTimerRunning.value
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    height: 46.h,
                    onTap: exercise.isDone.value
                        ? null
                        : () {
                            if (exercise.isTimerRunning.value) {
                              controller.pauseDuration(exercise);
                            } else {
                              controller.startDuration(exercise);
                            }
                          },
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: AppGradientButton(
                    text: 'Reset',
                    leadingIcon: Icons.restart_alt_rounded,
                    height: 46.h,
                    backgroundColor: isDark
                        ? AppColors.darkBorder
                        : AppColors.primarySoft,
                    textColor: AppColors.accent,
                    showShadow: false,
                    onTap: exercise.isDone.value
                        ? null
                        : () => controller.resetDuration(exercise),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          _noteField(exercise, controller, isDark),
        ],
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  // ─── Set Table Header ──────────────────────────────────────────────

  Widget _setTableHeader({required bool showKg, required bool isDark}) {
    final headerBg = isDark ? AppColors.darkSurfaceAlt : AppColors.primarySoft;
    final headerColor = isDark ? AppColors.darkTextMuted : AppColors.lightText;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: headerBg,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36.w,
            child: Text('SET', style: _headerStyle(headerColor)),
          ),
          SizedBox(width: 10.w),
          if (showKg) ...[
            Expanded(
              child: Center(child: Text('KG', style: _headerStyle(headerColor))),
            ),
            SizedBox(width: 8.w),
          ],
          Expanded(
            child: Center(child: Text('REPS', style: _headerStyle(headerColor))),
          ),
          SizedBox(width: 34.w),
        ],
      ),
    );
  }

  TextStyle _headerStyle(Color color) => TextStyle(
    fontSize: 11.5.sp,
    fontWeight: FontWeight.w700,
    color: color,
    letterSpacing: 0.5,
  );

  // ─── Set List ──────────────────────────────────────────────────────

  Widget _setList(
    BuildContext context,
    LoggingController controller,
    ActiveExerciseState exercise, {
    required bool showKg,
  }) {
    return Obx(
      () => Column(
        children: exercise.sets.asMap().entries.map((entry) {
          final index = entry.key;
          final set = entry.value;
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: _setRow(
              index: index,
              set: set,
              exercise: exercise,
              context: context,
              controller: controller,
              showKg: showKg,
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─── Set Row ───────────────────────────────────────────────────────

  Widget _setRow({
    required int index,
    required WorkoutSetState set,
    required ActiveExerciseState exercise,
    required BuildContext context,
    required LoggingController controller,
    required bool showKg,
  }) {
    return Obx(
      () => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _setNumberBadge(
            context,
            number: set.setNumber.value,
            isCompleted: set.isCompleted.value,
          ),
          SizedBox(width: 12.w),
          if (showKg) ...[
            Expanded(
              child: _stepper(
                context: context,
                valueText: set.kg.value % 1 == 0
                    ? '${set.kg.value.toInt()}'
                    : '${set.kg.value}',
                isEnabled: !set.isCompleted.value,
                onDecrement: () => controller.decrementKg(exercise, index),
                onIncrement: () => controller.incrementKg(exercise, index),
              ),
            ),
            SizedBox(width: 10.w),
          ],
          Expanded(
            child: _stepper(
              context: context,
              valueText: '${set.reps.value}',
              isEnabled: !set.isCompleted.value,
              onDecrement: () => controller.decrementReps(exercise, index),
              onIncrement: () => controller.incrementReps(exercise, index),
            ),
          ),
          SizedBox(width: 12.w),
          _completedCheckbox(
            context: context,
            exercise: exercise,
            index: index,
            isCompleted: set.isCompleted.value,
            onTap: () => controller.toggleSetCompleted(exercise, index),
          ),
        ],
      ),
    );
  }

  // ─── Stepper ───────────────────────────────────────────────────────

  Widget _stepper({
    required BuildContext context,
    required String valueText,
    required bool isEnabled,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _stepperButton(
            context: context,
            icon: Icons.remove,
            onTap: isEnabled ? onDecrement : null,
            isEnabled: isEnabled,
          ),
          SizedBox(width: 4.w),
          SizedBox(
            width: 34.w,
            child: Text(
              valueText,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: isEnabled
                    ? (isDark ? AppColors.darkText : AppColors.blackColor)
                    : (isDark ? AppColors.white38 : AppColors.lightDisabled),
              ),
            ),
          ),
          SizedBox(width: 4.w),
          _stepperButton(
            context: context,
            icon: Icons.add,
            onTap: isEnabled ? onIncrement : null,
            isEnabled: isEnabled,
          ),
        ],
      ),
    );
  }

  Widget _stepperButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback? onTap,
    required bool isEnabled,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isEnabled
        ? (isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurface)
        : (isDark ? AppColors.darkSurface : AppColors.lightSurface);
    final borderColor = isEnabled
        ? (isDark ? AppColors.darkBorderStrong : AppColors.lightBorder)
        : (isDark ? AppColors.darkSurfaceAlt : AppColors.lightBorder);
    final iconColor = isEnabled
        ? (isDark ? AppColors.darkText : AppColors.lightText)
        : (isDark ? AppColors.white30 : AppColors.lightDisabled);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30.w,
        height: 30.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: borderColor, width: 1.2),
          color: backgroundColor,
        ),
        child: Icon(icon, size: 14.sp, color: iconColor),
      ),
    );
  }

  // ─── Set Number Badge ──────────────────────────────────────────────

  Widget _setNumberBadge(
    BuildContext context, {
    required int number,
    required bool isCompleted,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 28.w,
      height: 28.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isCompleted
            ? AppColors.primaryColor
            : (isDark ? AppColors.darkBorder : AppColors.primarySoft),
      ),
      alignment: Alignment.center,
      child: Text(
        '$number',
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w700,
          color: isCompleted
              ? AppColors.onPrimary
              : (isDark ? AppColors.darkText : AppColors.lightText),
        ),
      ),
    );
  }

  // ─── Completed Checkbox ────────────────────────────────────────────

  Widget _completedCheckbox({
    required BuildContext context,
    required ActiveExerciseState exercise,
    required int index,
    required bool isCompleted,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      final isLoading = exercise.savingSetIndexes.contains(index);

      return GestureDetector(
        onTap: isLoading ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 28.w,
          height: 28.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7.r),
            color: isCompleted
                ? AppColors.primaryColor
                : (isDark ? AppColors.darkSurfaceAlt : AppColors.lightBackground),
            border: Border.all(
              color: isCompleted
                  ? AppColors.primaryColor
                  : (isDark
                        ? AppColors.darkBorderStrong
                        : AppColors.grey),
              width: 1.5,
            ),
          ),
          child: isLoading
              ? Padding(
                  padding: EdgeInsets.all(5.w),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isCompleted ? AppColors.onPrimary : AppColors.primaryColor,
                    ),
                  ),
                )
              : isCompleted
              ? Icon(
                  Icons.check_rounded,
                  size: 18.sp,
                  color: AppColors.onPrimary,
                )
              : null,
        ),
      );
    });
  }

  // ─── Cardio Fields ─────────────────────────────────────────────────

  Widget _cardioField(
    BuildContext context, {
    required String label,
    required IconData icon,
    required TextEditingController controller,
    required String hintText,
    required bool isDark,
  }) {
    final labelColor = isDark ? AppColors.darkText : AppColors.blackColor;
    final hintColor = isDark ? AppColors.white38 : AppColors.lightTextSubtle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16.sp, color: labelColor),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: labelColor,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Container(
          height: 48.h,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isDark
                  ? AppColors.darkBorderStrong
                  : AppColors.lightBorder,
              width: 1.0,
            ),
          ),
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: TextField(
            controller: controller,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: labelColor,
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: hintText,
              hintStyle: TextStyle(fontSize: 15.sp, color: hintColor),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }

  Widget _inclineField(
    BuildContext context,
    ActiveExerciseState exercise,
    bool isDark,
  ) {
    final labelColor = isDark ? AppColors.darkText : AppColors.blackColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.trending_up_rounded, size: 16.sp, color: labelColor),
            SizedBox(width: 6.w),
            Text(
              'Incline',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: labelColor,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Container(
          height: 48.h,
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isDark
                  ? AppColors.darkBorderStrong
                  : AppColors.lightBorder,
              width: 1.0,
            ),
          ),
          child: Row(
            children: [
              _stepperButton(
                context: context,
                icon: Icons.remove,
                onTap: () {
                  if (exercise.inclineValue.value > 0) {
                    exercise.inclineValue.value--;
                  }
                },
                isEnabled: true,
              ),
              Expanded(
                child: Obx(
                  () => Text(
                    '${exercise.inclineValue.value}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: labelColor,
                    ),
                  ),
                ),
              ),
              _stepperButton(
                context: context,
                icon: Icons.add,
                onTap: () => exercise.inclineValue.value++,
                isEnabled: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Note Field ────────────────────────────────────────────────────

  Widget _noteField(
    ActiveExerciseState exercise,
    LoggingController controller,
    bool isDark,
  ) {
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final hintColor =
        isDark ? AppColors.darkTextSubtle : AppColors.lightTextSubtle;
    final bgColor = isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurface;
    final borderColor =
        isDark ? AppColors.darkBorderStrong : AppColors.lightBorder;

    return Focus(
      onFocusChange: (hasFocus) {
        if (!hasFocus) {
          controller.saveExerciseNote(exercise);
        }
      },
      child: Container(
        height: 89.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: borderColor, width: 1.0),
        ),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        child: TextField(
          controller: exercise.noteController,
          maxLines: null,
          expands: true,
          textAlignVertical: TextAlignVertical.top,
          style: TextStyle(fontSize: 14.sp, color: textColor),
          onSubmitted: (_) => controller.saveExerciseNote(exercise),
          decoration: InputDecoration(
            isDense: true,
            hintText: 'Add a note about this exercise...',
            hintStyle: TextStyle(fontSize: 14.sp, color: hintColor),
            border: InputBorder.none,
            errorBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            enabledBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }

  // ─── Finish Workout Button ─────────────────────────────────────────

  Widget _finishWorkoutButton(LoggingController controller) {
    return Obx(
      () => AppGradientButton(
        text: 'Finish Workout',
        leadingIcon: Icons.check_rounded,
        iconSize: 20.sp,
        fontSize: 15.5.sp,
        height: 52.h,
        isLoading: controller.isSaving.value,
        onTap: controller.onFinishWorkout,
      ),
    );
  }
}

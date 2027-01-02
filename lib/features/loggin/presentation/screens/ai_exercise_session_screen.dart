import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:hawiisaac/features/loggin/controller/ai_exercise_session_controller.dart';

class AiExerciseSessionScreen extends StatelessWidget {
  const AiExerciseSessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AiExerciseSessionController());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBackground,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBackground,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20.sp,
            color: isDark ? AppColors.darkText : AppColors.lightText,
          ),
        ),
        centerTitle: true,
        title: Text(
          'Logging',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.darkText : AppColors.lightText,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: Center(child: _timerBadge(controller, isDark)),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Obx(() {
          if (controller.isLoading.value && !controller.hasExercises) {
            return Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }

          if (!controller.hasExercises) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Text(
                  controller.errorMessage.value.isEmpty
                      ? 'No active exercises found.'
                      : controller.errorMessage.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.lightTextSubtle,
                  ),
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                  children: [
                    // ── Completed exercises (Figma Node 25:6217) ──────
                    if (controller.completedExercises.isNotEmpty) ...[
                      for (final exercise in controller.completedExercises) ...[
                        _completedExerciseTile(
                          context,
                          exercise: exercise,
                          isDark: isDark,
                        ),
                        SizedBox(height: 16.h),
                      ],
                    ],

                    // ── Active exercise (Figma Node 25:6067 & 25:6217) ──
                    if (!controller.allExercisesCompleted) ...[
                      Text(
                        controller.currentExercise.name,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.darkText : AppColors.lightText,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Center(child: _currentExerciseTimer(controller)),
                      SizedBox(height: 20.h),
                      SizedBox(
                        width: double.infinity,
                        height: 52.h,
                        child: ElevatedButton(
                          onPressed: controller.isAdvancing.value
                              ? null
                              : () => controller.nextExercise(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Get.isDarkMode
                                ? AppColors.darkBorder
                                : AppColors.black,
                            foregroundColor: AppColors.white,
                            disabledBackgroundColor: Get.isDarkMode
                                ? AppColors.darkBorder
                                : AppColors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: controller.isAdvancing.value
                              ? SizedBox(
                                  width: 22.w,
                                  height: 22.w,
                                  child: const CircularProgressIndicator(
                                    color: AppColors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Text(
                                  controller.isLastExercise ? 'Done' : 'Next',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.white,
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                    ],

                    // ── Pending upcoming exercises (Figma Node 25:6067) ──
                    for (
                      var index = 0;
                      index < controller.pendingExercises.length;
                      index++
                    ) ...[
                      if (index > 0) SizedBox(height: 16.h),
                      _pendingExerciseTile(
                        context,
                        exercise: controller.pendingExercises[index],
                        isDark: isDark,
                      ),
                    ],
                  ],
                ),
              ),

              // ── Bottom Pinned Button "Finish workout" ─────────────
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                child: SizedBox(
                  width: double.infinity,
                  height: 52.h,
                  child: ElevatedButton(
                    onPressed: controller.isFinishing.value
                        ? null
                        : () => controller.finishWorkout(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: AppColors.darkBg,
                      disabledBackgroundColor: AppColors.primaryColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      shadowColor: AppColors.shadowStrong,
                    ),
                    child: controller.isFinishing.value
                        ? SizedBox(
                            width: 22.w,
                            height: 22.w,
                            child: const CircularProgressIndicator(
                              color: AppColors.darkBg,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Text(
                            'Finish workout',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkBg,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // ── Header Timer Pill Badge (Figma Node 25:6139) ───────────────────

  Widget _timerBadge(AiExerciseSessionController controller, bool isDark) {
    return Obx(
      () => Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.primarySoft,
          borderRadius: BorderRadius.circular(80.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.access_time_rounded,
              size: 13.sp,
              color: isDark ? AppColors.accent : AppColors.lightText,
            ),
            SizedBox(width: 6.w),
            Text(
              controller.formattedSessionRemainingTime,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.accent : AppColors.lightText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Dual Countdown Timer Boxes (Figma Node 25:6074) ────────────────

  Widget _currentExerciseTimer(AiExerciseSessionController controller) {
    return Obx(() {
      final seconds = controller.remainingSeconds.value;
      final left = (seconds ~/ 60).toString().padLeft(2, '0');
      final right = (seconds % 60).toString().padLeft(2, '0');

      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _timeBox(left),
          SizedBox(width: 8.w),
          _timeBox(right),
        ],
      );
    });
  }

  Widget _timeBox(String value) {
    return Container(
      width: 48.w,
      height: 42.h,
      decoration: BoxDecoration(
        color: AppColors.lightTextMuted,
        borderRadius: BorderRadius.circular(7.r),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            offset: Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        value,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.white,
        ),
      ),
    );
  }

  // ── Completed Exercise Card (Figma Node 25:6221) ───────────────────

  Widget _completedExerciseTile(
    BuildContext context, {
    required AiExerciseSessionItem exercise,
    required bool isDark,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Container(
            width: 28.w,
            height: 28.w,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryColor,
            ),
            alignment: Alignment.center,
            child: Text(
              '${exercise.order}',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.pureBlack,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  exercise.tags,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.lightTextSubtle,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Done',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.accent : AppColors.lightText,
            ),
          ),
        ],
      ),
    );
  }

  // ── Pending Upcoming Exercise Card (Figma Node 25:6079) ────────────

  Widget _pendingExerciseTile(
    BuildContext context, {
    required AiExerciseSessionItem exercise,
    required bool isDark,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Container(
            width: 28.w,
            height: 28.w,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryColor,
            ),
            alignment: Alignment.center,
            child: Text(
              '${exercise.order}',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.pureBlack,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  exercise.tags,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.lightTextSubtle,
                  ),
                ),
              ],
            ),
          ),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${exercise.seconds > 0 ? exercise.seconds : 45}',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.accent
                        : AppColors.lightText,
                  ),
                ),
                TextSpan(
                  text: 's',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppColors.accent
                        : AppColors.lightText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/features/bottom_navigation/controllers/bottom_navigation_controller.dart';
import 'package:hawiisaac/features/home/controller/browse_workouts_controller.dart';
import 'package:hawiisaac/features/home/model/browse_workout_item.dart';
import 'package:hawiisaac/features/home/presentation/widgets/browse_workouts_widgets.dart';
import 'package:hawiisaac/features/scan/presentation/screens/exercise_detail_view.dart';
import 'package:hawiisaac/routes/app_routes.dart';

class BrowseWorkoutsScreen extends StatelessWidget {
  const BrowseWorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BrowseWorkoutsController());
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightSurface;
    final navyColor = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedColor = isDark
        ? AppColors.darkTextMuted
        : AppColors.lightTextMuted;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: navyColor,
                          size: 20.sp,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          if (Get.key.currentState?.canPop() ?? false) {
                            Get.back();
                          } else if (Get.isRegistered<
                            BottomNavigationController
                          >()) {
                            Get.find<BottomNavigationController>().changeTab(0);
                          }
                        },
                      ),
                      Expanded(
                        child: Text(
                          'Browse Workouts',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: navyColor,
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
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
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.primarySoft,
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
                  SizedBox(height: 4.h),
                  Text(
                    'Choose the muscle group you want to train.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            BrowseWorkoutsFilterBar(controller: controller),
            SizedBox(height: 6.h),
            Expanded(
              child: BrowseWorkoutsList(
                controller: controller,
                onWorkoutTap: _openWorkout,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openWorkout(BrowseWorkoutItem workout) {
    Get.to(
      () => const ExerciseDetailView(),
      arguments: <String, dynamic>{
        ...workout.detailArguments,
        'access_source': 'browse',
      },
    );
  }
}

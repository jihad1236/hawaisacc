import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/features/bottom_navigation/controllers/bottom_navigation_controller.dart';
import 'package:hawiisaac/features/scan/controller/exercise_detail_controller.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_action_bar.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_detail_colors.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_detail_header.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_detail_skeleton.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_error_view.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_hero_media.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_info_chips.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_instructions_card.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_stats_row.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/exercise_target_muscles_card.dart';
import 'package:hawiisaac/features/scan/presentation/widgets/exercise_detail/log_sets_card.dart';
import 'package:hawiisaac/routes/app_routes.dart';

/// Exercise detail: media, quick facts, instructions, muscles and set logging.
/// Every section is a reusable widget under `presentation/widgets/exercise_detail/`.
class ExerciseDetailView extends StatelessWidget {
  const ExerciseDetailView({super.key});

  void _openProfile() {
    if (Get.isRegistered<BottomNavigationController>()) {
      Get.find<BottomNavigationController>().changeTab(4);
      Get.back();
    } else {
      Get.toNamed(AppRoute.getProfileScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ExerciseDetailController());
    final colors = ExerciseDetailColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const ExerciseDetailSkeleton();
        }

        if (controller.hasError.value) {
          return ExerciseErrorView(
            message: controller.errorMessage.value,
            onRetry: controller.retry,
            onBack: Get.back,
          );
        }

        final muscles = controller.muscleTags.keys.toList(growable: false);

        return SafeArea(
          child: Column(
            children: [
              ExerciseDetailHeader(
                title: controller.exerciseName,
                onBack: Get.back,
                onProfile: _openProfile,
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                  child: Column(
                    children: [
                      ExerciseHeroMedia(
                        imageUrl: controller.imageUrl,
                        videoUrl: controller.videoUrl,
                        attribution: controller.attribution,
                      ),
                      SizedBox(height: 14.h),
                      ExerciseInfoChips(
                        category: controller.category,
                        difficulty: controller.difficulty,
                        equipment: controller.equipmentName,
                      ),
                      SizedBox(height: 14.h),
                      ExerciseStatsRow(
                        sets: controller.sets,
                        reps: controller.reps,
                        rest: controller.rest,
                        duration: controller.duration,
                      ),
                      SizedBox(height: 16.h),
                      ExerciseInstructionsCard(
                        description: controller.description,
                        steps: controller.steps,
                      ),
                      if (muscles.isNotEmpty) ...[
                        SizedBox(height: 14.h),
                        ExerciseTargetMusclesCard(
                          muscles: muscles,
                          primary: controller.primaryMuscle,
                          images: controller.muscleImages,
                        ),
                      ],
                      SizedBox(height: 14.h),
                      LogSetsCard(
                        sets: controller.loggedSets,
                        onRepsChanged: controller.updateSetReps,
                        onWeightChanged: controller.updateSetWeight,
                        onToggleDone: controller.toggleSetCompleted,
                        onAddSet: controller.addSetRow,
                      ),
                    ],
                  ),
                ),
              ),
              ExerciseActionBar(
                isSaving: controller.isSavingWorkout,
                isFinishing: controller.isFinishingWorkout,
                onSave: controller.saveWorkout,
                onFinish: controller.finishWorkout,
              ),
            ],
          ),
        );
      }),
    );
  }
}

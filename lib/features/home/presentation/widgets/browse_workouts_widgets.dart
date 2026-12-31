import 'package:hawiisaac/core/utils/helpers/secure_url.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/core/common/widgets/app_shimmer.dart';
import 'package:hawiisaac/core/utils/constants/colors.dart';
import 'package:hawiisaac/features/bottom_navigation/controllers/bottom_navigation_controller.dart';
import 'package:hawiisaac/features/home/controller/browse_workouts_controller.dart';
import 'package:hawiisaac/features/home/model/browse_workout_item.dart';
import 'package:hawiisaac/features/home/model/plan_detail_model.dart';
import 'package:hawiisaac/features/home/services/plan_api_service.dart';
import 'package:hawiisaac/routes/app_routes.dart';

class BrowseWorkoutsIntro extends StatefulWidget {
  const BrowseWorkoutsIntro({super.key});

  @override
  State<BrowseWorkoutsIntro> createState() => _BrowseWorkoutsIntroState();
}

class _BrowseWorkoutsIntroState extends State<BrowseWorkoutsIntro> {
  final PlanApiService _planApiService = PlanApiService();
  PlanDetailResponse? _gymPlan;
  PlanDetailResponse? _homePlan;
  bool _isLoading = true;
  String? _errorMessage;

  static const _locations = ['Gym', 'Home'];
  static const _regions = ['Upper Body', 'Lower Body', 'Core'];
  int _locationIndex = 0;
  int _regionIndex = 0;
  String _category = 'All';

  @override
  void initState() {
    super.initState();
    _loadFreeBeginnerPlans();
  }

  Future<void> _loadFreeBeginnerPlans() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final result = await _planApiService.getNewToFitnessPlans();
      if (!mounted) return;
      setState(() {
        _gymPlan = result['gym'];
        _homePlan = result['home'];
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage =
            'Unable to load beginner plans. Please check your connection and try again.';
      });
    }
  }

  PlanDetailResponse? get _plan => _locationIndex == 0 ? _gymPlan : _homePlan;

  void _openPlan(PlanDetailResponse plan) {
    Get.toNamed(
      AppRoute.getWarmUpDetailsScreen(),
      arguments: <String, String>{
        'id': plan.id.toString(),
        'title': plan.title,
        'tags': _locationIndex == 0 ? 'Gym Plan' : 'Home Plan',
        'access_source': 'plan',
      },
    );
  }

  void _openExercise(PlanExerciseItem exercise, int planId) {
    Get.toNamed(
      AppRoute.exeesiceDetailScreen,
      arguments: <String, dynamic>{
        'id': exercise.workoutId ?? exercise.id,
        'title': exercise.title,
        'description': exercise.description,
        'imageUrl': exercise.image ?? '',
        'muscleGroups': exercise.targetMuscles,
        'access_source': 'plan',
        'plan_id': planId,
      },
    );
  }

  /// Which of the three tabs an exercise belongs to (cardio sits with legs).
  String _regionOf(PlanExerciseItem exercise) {
    switch (exercise.ulc?.toLowerCase()) {
      case 'upper':
        return 'Upper Body';
      case 'core':
        return 'Core';
      default:
        return 'Lower Body';
    }
  }

  /// Same body-part names as the chips on the Workouts tab.
  String _categoryOf(PlanExerciseItem exercise) {
    if (_regionOf(exercise) == 'Core') return 'Core';
    if (_regionOf(exercise) == 'Lower Body') return 'Legs';
    switch (exercise.muscleGroup?.toLowerCase()) {
      case 'biceps':
      case 'triceps':
      case 'forearms':
        return 'Arms';
      case 'delts':
        return 'Shoulders';
      case 'pectorals':
        return 'Chest';
      default:
        return 'Back';
    }
  }

  BrowseWorkoutItem _toWorkout(PlanExerciseItem exercise) => BrowseWorkoutItem(
    id: exercise.workoutId ?? exercise.id,
    title: exercise.title,
    description: exercise.description,
    image: exercise.image,
    bodyPart: _categoryOf(exercise),
    difficulty: exercise.difficultyLevel ?? 'Beginner',
    targetMuscles: exercise.targetMuscles,
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0A0F1A) : const Color(0xFFF6F9FE);
    final navyColor = isDark ? Colors.white : const Color(0xFF0B2253);
    final mutedColor = isDark
        ? const Color(0xFF9FB0CA)
        : const Color(0xFF475B7D);

    final plan = _plan;
    final regionExercises = (plan?.exercises ?? const <PlanExerciseItem>[])
        .where((e) => _regionOf(e) == _regions[_regionIndex])
        .toList(growable: false);
    final categories = <String>{
      'All',
      ...regionExercises.map(_categoryOf),
    }.toList(growable: false);
    final visible = regionExercises
        .where((e) => _category == 'All' || _categoryOf(e) == _category)
        .toList(growable: false);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
              child: Row(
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
                      'New to Fitness?',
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
                            ? const Color(0xFF1E2D45)
                            : const Color(0xFFE2EEFC),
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
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primaryColor,
                onRefresh: _loadFreeBeginnerPlans,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
                            child: Text(
                              "Whether you're starting out at the gym or prefer exercising from home, we have a workout programme to help you get started, build confidence, and reach your fitness goals.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: mutedColor,
                                fontSize: 13.sp,
                                height: 1.45,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          _SegmentedBar(
                            labels: _locations,
                            selectedIndex: _locationIndex,
                            onSelected: (index) => setState(() {
                              _locationIndex = index;
                              _category = 'All';
                            }),
                          ),
                          SizedBox(height: 8.h),
                          _SegmentedBar(
                            labels: _regions,
                            selectedIndex: _regionIndex,
                            onSelected: (index) => setState(() {
                              _regionIndex = index;
                              _category = 'All';
                            }),
                          ),
                          SizedBox(height: 6.h),
                          if (categories.length > 2)
                            _CategoryChips(
                              categories: categories,
                              selected: _category,
                              onSelected: (category) =>
                                  setState(() => _category = category),
                            ),
                          if (plan != null && plan.schedule.isNotEmpty)
                            TextButton.icon(
                              onPressed: () => _openPlan(plan),
                              icon: const Icon(Icons.calendar_month_rounded),
                              label: Text(
                                'View ${plan.totalDays}-day ${_locations[_locationIndex].toLowerCase()} programme',
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFF1074DC),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (_isLoading && plan == null)
                      _messageSliver(
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 40.h),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ),
                      )
                    else if (_errorMessage != null && plan == null)
                      _messageSliver(
                        _BrowseWorkoutsMessage(
                          icon: Icons.wifi_off_rounded,
                          title: 'Unable to load workouts',
                          message: _errorMessage!,
                          actionLabel: 'Try again',
                          onAction: _loadFreeBeginnerPlans,
                        ),
                      )
                    else if (plan == null || visible.isEmpty)
                      _messageSliver(
                        _BrowseWorkoutsMessage(
                          icon: Icons.fitness_center_rounded,
                          title: 'No workouts found',
                          message:
                              'Try another body part to explore more exercises.',
                          actionLabel: 'Refresh',
                          onAction: _loadFreeBeginnerPlans,
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 32.h),
                        sliver: SliverList.separated(
                          itemCount: visible.length,
                          separatorBuilder: (_, _) => SizedBox(height: 11.h),
                          itemBuilder: (context, index) => BrowseWorkoutCard(
                            workout: _toWorkout(visible[index]),
                            onTap: () => _openExercise(visible[index], plan.id),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _messageSliver(Widget child) => SliverToBoxAdapter(child: child);
}

class BrowseWorkoutsFilterBar extends StatelessWidget {
  const BrowseWorkoutsFilterBar({super.key, required this.controller});

  final BrowseWorkoutsController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _SegmentedBar(
        labels: controller.filters.map((f) => f.label).toList(),
        selectedIndex: controller.selectedFilterIndex.value,
        onSelected: controller.selectFilter,
      ),
    );
  }
}

class _SegmentedBar extends StatelessWidget {
  const _SegmentedBar({
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final containerBg = isDark
        ? const Color(0xFF131C2B)
        : const Color(0xFFE4EFFB);
    final inactiveText = isDark
        ? const Color(0xFF9FB0CA)
        : const Color(0xFF0B2253);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(4.r),
      height: 46.h,
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: BorderRadius.circular(30.r),
      ),
      child: Row(
        children: List.generate(labels.length, (index) {
          final isSelected = selectedIndex == index;

          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF1074DC)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Center(
                  child: Text(
                    labels[index],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? Colors.white : inactiveText,
                      fontSize: 13.5.sp,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class BrowseWorkoutsList extends StatelessWidget {
  const BrowseWorkoutsList({
    super.key,
    required this.controller,
    required this.onWorkoutTap,
  });

  final BrowseWorkoutsController controller;
  final ValueChanged<BrowseWorkoutItem> onWorkoutTap;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.workouts.isEmpty) {
        return const BrowseWorkoutsSkeletonList();
      }

      if (controller.errorMessage.value.isNotEmpty &&
          controller.workouts.isEmpty) {
        return _BrowseWorkoutsMessage(
          icon: Icons.wifi_off_rounded,
          title: 'Unable to load workouts',
          message: controller.errorMessage.value,
          actionLabel: 'Try again',
          onAction: controller.refreshWorkouts,
        );
      }

      final categories = controller.availableCategories;
      final visibleWorkouts = controller.filteredWorkouts;

      if (visibleWorkouts.isEmpty) {
        return const _BrowseWorkoutsMessage(
          icon: Icons.fitness_center_rounded,
          title: 'No workouts found',
          message: 'Try another body part to explore more exercises.',
        );
      }

      return Column(
        children: [
          if (categories.length > 2)
            _CategoryChips(
              categories: categories,
              selected: controller.selectedCategory.value,
              onSelected: controller.selectCategory,
            ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primaryColor,
              backgroundColor: Theme.of(context).cardColor,
              onRefresh: controller.refreshWorkouts,
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification.metrics.pixels >=
                      notification.metrics.maxScrollExtent - 250) {
                    controller.loadMoreWorkouts();
                  }
                  return false;
                },
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 120.h),
                  itemCount:
                      visibleWorkouts.length +
                      (controller.isLoadingMore.value ? 1 : 0),
                  separatorBuilder: (_, _) => SizedBox(height: 11.h),
                  itemBuilder: (context, index) {
                    if (index >= visibleWorkouts.length) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryColor,
                          ),
                        ),
                      );
                    }
                    final workout = visibleWorkouts[index];
                    return BrowseWorkoutCard(
                      workout: workout,
                      onTap: () => onWorkoutTap(workout),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: categories.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = selected == cat;
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return ChoiceChip(
            label: Text(
              cat,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : (isDark
                          ? const Color(0xFF9FB0CA)
                          : const Color(0xFF0B2253)),
              ),
            ),
            selected: isSelected,
            selectedColor: const Color(0xFF1074DC),
            backgroundColor: isDark
                ? const Color(0xFF131C2B)
                : const Color(0xFFE4EFFB),
            side: BorderSide.none,
            showCheckmark: false,
            onSelected: (_) => onSelected(cat),
          );
        },
      ),
    );
  }
}

class BrowseWorkoutCard extends StatelessWidget {
  const BrowseWorkoutCard({
    super.key,
    required this.workout,
    required this.onTap,
  });

  final BrowseWorkoutItem workout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark
        ? const Color(0xFF131C2B)
        : const Color(0xFFEFF5FC);
    final borderColor = isDark
        ? const Color(0xFF23324B)
        : const Color(0xFFDCE8F8);
    final titleColor = isDark ? Colors.white : const Color(0xFF0B2253);
    final secondaryColor = isDark
        ? const Color(0xFF9FB0CA)
        : const Color(0xFF475B7D);

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(10.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: borderColor),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                  color: const Color(0xFF1074DC).withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: Row(
            children: [
              _WorkoutThumbnail(workout: workout, isDark: isDark),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 15.5.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      workout.metaDisplay,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFF1074DC),
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (workout.description.trim().isNotEmpty ||
                        workout.targetMuscles.isNotEmpty) ...[
                      SizedBox(height: 3.h),
                      Text(
                        workout.description.trim().isNotEmpty
                            ? workout.description.trim()
                            : workout.targetMuscles.take(2).join(', '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: secondaryColor,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E2D45)
                      : const Color(0xFFDCECFB),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'VIEW WORKOUT',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1074DC),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 13.sp,
                      color: const Color(0xFF1074DC),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkoutThumbnail extends StatelessWidget {
  const _WorkoutThumbnail({required this.workout, required this.isDark});

  final BrowseWorkoutItem workout;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final image = workout.image;
    return ClipRRect(
      borderRadius: BorderRadius.circular(15.r),
      child: SizedBox(
        width: 76.w,
        height: 76.w,
        child: image == null || image.isEmpty
            ? _placeholder
            : CachedNetworkImage(
                imageUrl: _httpsUrl(image),
                fit: BoxFit.cover,
                placeholder: (_, _) => AppShimmer(child: _placeholder),
                errorWidget: (_, _, _) => _placeholder,
              ),
      ),
    );
  }

  Widget get _placeholder => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: isDark
            ? const [Color(0xFF203A52), Color(0xFF152431)]
            : const [Color(0xFFE7F8F8), Color(0xFFD7EAF0)],
      ),
    ),
    child: Icon(
      Icons.fitness_center_rounded,
      color: isDark
          ? Colors.white.withValues(alpha: 0.6)
          : const Color(0xFF3B7F88),
      size: 30.sp,
    ),
  );

  String _httpsUrl(String url) =>
      url.startsWith('http://') ? url.toSecureUrl() : url;
}

class BrowseWorkoutsSkeletonList extends StatelessWidget {
  const BrowseWorkoutsSkeletonList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 20.h),
      itemCount: 6,
      separatorBuilder: (_, _) => SizedBox(height: 11.h),
      itemBuilder: (_, _) => AppShimmer(
        child: Container(
          height: 98.h,
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF202938)
                : const Color(0xFFE7EBF0),
            borderRadius: BorderRadius.circular(20.r),
          ),
        ),
      ),
    );
  }
}

class _BrowseWorkoutsMessage extends StatelessWidget {
  const _BrowseWorkoutsMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      shrinkWrap: true,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(32.w, 70.h, 32.w, 20.h),
      children: [
        Center(
          child: Container(
            width: 72.r,
            height: 72.r,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 34.sp, color: AppColors.primaryColor),
          ),
        ),
        SizedBox(height: 18.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark ? Colors.white : const Color(0xFF111111),
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDark ? const Color(0xFF9DA9BC) : const Color(0xFF737B88),
            fontSize: 13.sp,
            height: 1.45,
          ),
        ),
        if (actionLabel != null && onAction != null) ...[
          SizedBox(height: 18.h),
          Center(
            child: OutlinedButton(
              onPressed: onAction,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryColor,
                side: const BorderSide(color: AppColors.primaryColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
              child: Text(actionLabel!),
            ),
          ),
        ],
      ],
    );
  }
}

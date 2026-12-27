import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/core/services/app_loading_service.dart';
import 'package:hawiisaac/features/authentication/services/auth_exception.dart';
import 'package:hawiisaac/features/home/controller/home_controller.dart';
import 'package:hawiisaac/features/loggin/services/loggin_api_service.dart';
import 'package:hawiisaac/features/progress/controller/progress_controller.dart';
import 'package:hawiisaac/features/scan/model/scan_exercise_detail.dart';
import 'package:hawiisaac/features/scan/model/workout_item.dart';
import 'package:hawiisaac/features/scan/services/equipment_api_service.dart';
import 'package:hawiisaac/features/sessions/services/session_api_service.dart';
import 'package:hawiisaac/features/bottom_navigation/controllers/bottom_navigation_controller.dart';
import 'package:hawiisaac/features/loggin/controller/logging_controller.dart';
import 'package:hawiisaac/features/loggin/model/workout_logging_preset.dart';
import 'package:hawiisaac/features/profile/controller/user_subscription_controller.dart';
import 'package:hawiisaac/routes/app_routes.dart';

class InlineWorkoutSetRow {
  InlineWorkoutSetRow({
    required this.setNumber,
    this.reps = '10',
    this.weightKg = '20',
    this.isCompleted = false,
  });

  final int setNumber;
  String reps;
  String weightKg;
  bool isCompleted;
}

class ExerciseDetailController extends GetxController {
  final SessionApiService _sessionApiService = SessionApiService();
  final EquipmentApiService _equipmentApiService = EquipmentApiService();
  final LogginApiService _logginApiService = LogginApiService();
  final RxBool isLoading = true.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isStartingWorkout = false.obs;
  final RxBool isSavingWorkout = false.obs;
  final RxBool isFinishingWorkout = false.obs;

  // ─── Access Control Metadata ─────────────────────────────────────
  String? accessSource;
  int? planId;
  int? scanId;

  // ─── Exercise Info ───────────────────────────────────────────────
  String exerciseName = '';
  String description = '';
  String category = '';
  String muscleGroup = '';
  String imageUrl = '';
  String videoUrl = '';
  String attribution = '';
  String difficulty = '';
  String equipmentName = '';
  String primaryMuscle = '';
  int workoutId = 0;
  bool isCardioWorkout = false;

  // ─── Inline Set Logging Rows ─────────────────────────────────────
  final RxList<InlineWorkoutSetRow> loggedSets = <InlineWorkoutSetRow>[].obs;

  // ─── Stats ───────────────────────────────────────────────────────
  String sets = '';
  String reps = '';
  String rest = '';
  String duration = '';
  String time = '';
  String distance = '';
  String speed = '';
  String incline = '';
  String kg = '';

  // ─── Muscle Tags ─────────────────────────────────────────────────
  Map<String, bool> muscleTags = {};

  // ─── How-to Steps ────────────────────────────────────────────────
  List<String> steps = [];

  @override
  void onInit() {
    super.onInit();

    final arguments = Get.arguments;
    if (arguments is Map) {
      _applyWorkout(arguments);
    }

    _initDefaultSets();
    _loadWorkoutDetail();
  }

  void _initDefaultSets() {
    if (loggedSets.isNotEmpty) return;
    final defaultReps = _extractFirstInt(reps, fallback: 10).toString();
    final defaultWeight = kg.isNotEmpty ? kg : '20';
    loggedSets.assignAll([
      InlineWorkoutSetRow(setNumber: 1, reps: defaultReps, weightKg: defaultWeight),
      InlineWorkoutSetRow(setNumber: 2, reps: defaultReps, weightKg: defaultWeight),
      InlineWorkoutSetRow(setNumber: 3, reps: defaultReps, weightKg: defaultWeight),
    ]);
  }

  int _extractFirstInt(String raw, {int fallback = 10}) {
    final match = RegExp(r'\d+').firstMatch(raw);
    if (match == null) return fallback;
    return int.tryParse(match.group(0) ?? '') ?? fallback;
  }

  void addSetRow() {
    final nextNum = loggedSets.length + 1;
    final last = loggedSets.isNotEmpty ? loggedSets.last : null;
    loggedSets.add(
      InlineWorkoutSetRow(
        setNumber: nextNum,
        reps: last?.reps ?? '10',
        weightKg: last?.weightKg ?? '20',
      ),
    );
  }

  void updateSetReps(int index, String value) {
    if (index < 0 || index >= loggedSets.length) return;
    loggedSets[index].reps = value;
  }

  void updateSetWeight(int index, String value) {
    if (index < 0 || index >= loggedSets.length) return;
    loggedSets[index].weightKg = value;
  }

  void toggleSetCompleted(int index) {
    if (index < 0 || index >= loggedSets.length) return;
    loggedSets[index].isCompleted = !loggedSets[index].isCompleted;
    loggedSets.refresh();
  }

  Future<void> _syncLoggedSetsToSession() async {
    await _logginApiService.addExerciseToSession(
      exerciseId: workoutId,
      targetTimeSeconds: 45,
      accessSource: accessSource,
      planId: planId,
      scanId: scanId,
    );

    for (final row in loggedSets) {
      final parsedReps = int.tryParse(row.reps.trim()) ?? 0;
      final parsedWeight = double.tryParse(row.weightKg.trim()) ?? 0.0;
      if (parsedReps > 0 || parsedWeight > 0 || row.isCompleted) {
        await _logginApiService.logStrengthSet(
          exerciseId: workoutId,
          setNumber: row.setNumber,
          weightKg: parsedWeight,
          reps: parsedReps > 0 ? parsedReps : 10,
          isCompleted: row.isCompleted,
        );
      }
    }
  }

  Future<void> saveWorkout() async {
    if (isSavingWorkout.value || isFinishingWorkout.value || workoutId <= 0) {
      return;
    }
    isSavingWorkout.value = true;
    try {
      await _syncLoggedSetsToSession();
      await _logginApiService.saveActiveSession();
      AppLoadingService.showSuccess(
        'Workout Saved',
        'Your sets have been saved. You can resume anytime.',
      );
    } on AuthException catch (e) {
      if (e.statusCode == 403) {
        Get.toNamed(AppRoute.getPremiumScreen());
      } else {
        AppLoadingService.showError('Save Failed', e.message);
      }
    } catch (_) {
      AppLoadingService.showError(
        'Save Failed',
        'Could not save workout right now. Please try again.',
      );
    } finally {
      isSavingWorkout.value = false;
    }
  }

  Future<void> finishWorkout() async {
    if (isFinishingWorkout.value || isSavingWorkout.value || workoutId <= 0) {
      return;
    }
    isFinishingWorkout.value = true;
    try {
      await _syncLoggedSetsToSession();
      await _logginApiService.finishActiveSession();

      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().fetchTodayProgress();
      }
      if (Get.isRegistered<ProgressController>()) {
        Get.find<ProgressController>().refreshProgress();
      }

      AppLoadingService.showSuccess(
        'Workout Completed',
        '$exerciseName logged to your Daily Activity & Progress!',
      );
      Get.back();
    } on AuthException catch (e) {
      if (e.statusCode == 403) {
        Get.toNamed(AppRoute.getPremiumScreen());
      } else {
        AppLoadingService.showError('Finish Failed', e.message);
      }
    } catch (_) {
      AppLoadingService.showError(
        'Finish Failed',
        'Could not finish workout right now. Please try again.',
      );
    } finally {
      isFinishingWorkout.value = false;
    }
  }

  void retry() {
    _loadWorkoutDetail();
  }

  // ─── Actions ─────────────────────────────────────────────────────
  Future<void> addToWorkout() async {
    if (isStartingWorkout.value) return;
    // Viewing details is free; starting a workout requires HYKX Pro.
    if (Get.isRegistered<UserSubscriptionController>() &&
        !Get.find<UserSubscriptionController>().ensureProAccess(
          message: 'Upgrade to HYKX Pro to start and log workouts.',
        )) {
      return;
    }
    await _startWorkoutLog();
  }

  void _applyWorkout(Map<dynamic, dynamic> workout) {
    workoutId = int.tryParse(workout['id']?.toString() ?? '') ?? 0;
    accessSource = workout['access_source']?.toString();
    planId = int.tryParse(workout['plan_id']?.toString() ?? '');
    scanId = int.tryParse(workout['scan_id']?.toString() ?? '');
    final title = workout['title']?.toString() ?? '';
    final descVal = workout['description']?.toString() ?? '';
    if (descVal.isNotEmpty) description = descVal;
    final categoryValue = workout['category']?.toString() ?? '';
    final equipmentValue = workout['equipment']?.toString() ?? '';
    final imageValue = workout['imageUrl']?.toString() ?? '';
    final videoValue = workout['video']?.toString() ?? '';
    final workoutTypeValue = workout['workoutType']?.toString() ?? '';
    final usesValue = workout['uses'];

    if (title.isNotEmpty) exerciseName = title;
    if (categoryValue.isNotEmpty) category = categoryValue;
    if (equipmentValue.isNotEmpty) muscleGroup = equipmentValue;
    if (imageValue.isNotEmpty) imageUrl = imageValue;
    if (videoValue.isNotEmpty && videoValue != 'null') videoUrl = videoValue;
    isCardioWorkout =
        workoutTypeValue.toLowerCase() == 'cardio' ||
        time.isNotEmpty ||
        distance.isNotEmpty ||
        speed.isNotEmpty ||
        incline.isNotEmpty;

    sets = workout['sets']?.toString().trim() ?? '';
    reps = workout['reps']?.toString().trim() ?? '';
    rest = workout['rest']?.toString().trim() ?? '';
    duration = workout['duration']?.toString().trim() ?? '';
    time = _normalizeMetricValue(workout['time']);
    distance = _normalizeMetricValue(workout['distance']);
    speed = _normalizeMetricValue(workout['speed']);
    incline = _normalizeMetricValue(workout['incline']);
    kg = _normalizeMetricValue(workout['kg'] ?? workout['weight']);

    final muscles = workout['muscleGroups'];
    if (muscles is List && muscles.isNotEmpty) {
      muscleTags = {
        for (final entry in muscles.asMap().entries)
          entry.value.toString(): entry.key == 0,
      };
    } else {
      muscleTags = {};
    }

    if (usesValue is List && usesValue.isNotEmpty) {
      steps = usesValue.map((use) => use.toString()).toList(growable: false);
    } else if (description.isNotEmpty) {
      steps = [description];
    } else {
      steps = [];
    }
  }

  Future<void> _loadWorkoutDetail() async {
    if (workoutId <= 0) {
      isLoading.value = false;
      if (exerciseName.isEmpty) {
        hasError.value = true;
        errorMessage.value = 'Exercise information is missing.';
      }
      return;
    }

    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';

    try {
      try {
        // GET /api/workouts/{id}/ is the source of truth for every workout.
        final scanDetail = await _equipmentApiService.getWorkoutExerciseDetail(
          workoutId,
          accessSource: accessSource,
          planId: planId,
          scanId: scanId,
        );
        _applyScanExerciseDetail(scanDetail);
        if (videoUrl.trim().isEmpty) {
          await _fillMissingVideoFromWorkout();
        }
        isLoading.value = false;
        return;
      } on AuthException catch (e) {
        if (e.statusCode == 403) rethrow;
        debugPrint('Scan exercise detail API error, trying workout detail: $e');
      } catch (e) {
        debugPrint('Scan exercise detail API error, trying workout detail: $e');
      }

      final detail = await _equipmentApiService.getWorkoutById(
        workoutId,
        accessSource: accessSource,
        planId: planId,
        scanId: scanId,
      );
      _applyWorkoutDetail(detail);
    } on AuthException catch (error) {
      if (error.statusCode == 403) {
        isLoading.value = false;
        Get.offNamed(
          AppRoute.getPremiumScreen(),
          arguments: {'reason': error.message},
        );
        return;
      }
      if (exerciseName.isEmpty) {
        hasError.value = true;
        errorMessage.value = error.message;
      } else {
        AppLoadingService.showError('Exercise Load Failed', error.message);
      }
    } catch (_) {
      if (exerciseName.isEmpty) {
        hasError.value = true;
        errorMessage.value =
            'Unable to load exercise details. Please check your connection.';
      } else {
        AppLoadingService.showError(
          'Exercise Load Failed',
          'Something went wrong. Please try again.',
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// The scan-exercise endpoint may omit the video; the workout endpoint
  /// often has it. Best-effort: failures are ignored.
  Future<void> _fillMissingVideoFromWorkout() async {
    try {
      final workout = await _equipmentApiService.getWorkoutById(
        workoutId,
        accessSource: accessSource,
        planId: planId,
        scanId: scanId,
      );
      final v = workout.video.trim();
      if (v.isNotEmpty && v != 'null') videoUrl = v;
    } catch (e) {
      debugPrint('Workout video fallback failed: $e');
    }
  }

  void _applyScanExerciseDetail(ScanExerciseDetail detail) {
    workoutId = detail.id;
    exerciseName = detail.displayName;
    category = detail.flag.isNotEmpty
        ? detail.flag
        : (detail.exerciseType.isNotEmpty ? detail.exerciseType : '');
    muscleGroup = detail.primaryMuscle.isNotEmpty
        ? detail.primaryMuscle
        : (detail.difficulty.isNotEmpty ? detail.difficulty : '');

    if (detail.image != null && detail.image!.isNotEmpty) {
      imageUrl = detail.image!;
    }
    if (detail.video != null && detail.video!.isNotEmpty) {
      videoUrl = detail.video!;
    }
    attribution = detail.attribution;
    difficulty = detail.difficulty.isNotEmpty ? detail.difficulty : detail.level;
    equipmentName = detail.equipmentTitle;
    primaryMuscle = detail.primaryMuscle;

    sets = detail.sets;
    reps = detail.reps;
    rest = detail.rest;
    if (detail.durationMinutes > 0) {
      duration = '${detail.durationMinutes} min';
    }

    final tags = detail.displayTags;
    if (tags.isNotEmpty) {
      muscleTags = {for (final tag in tags) tag: true};
    } else {
      muscleTags = {};
    }

    if (detail.description.trim().isNotEmpty) {
      description = detail.description.trim();
    }
    steps = detail.displaySteps;
  }

  void _applyWorkoutDetail(WorkoutItem workout) {
    workoutId = workout.id;
    exerciseName = workout.name.isNotEmpty ? workout.name : exerciseName;
    if (workout.description.trim().isNotEmpty) {
      description = workout.description.trim();
    }
    category = workout.category.name.isNotEmpty
        ? workout.category.name
        : category;
    muscleGroup = workout.equipment.name.isNotEmpty
        ? workout.equipment.name
        : muscleGroup;
    imageUrl = workout.banner.isNotEmpty ? workout.banner : imageUrl;
    videoUrl = workout.video.isNotEmpty ? workout.video : videoUrl;
    isCardioWorkout = workout.workoutType.toLowerCase() == 'cardio';

    if (workout.sets.isNotEmpty) sets = workout.sets;
    if (workout.reps.isNotEmpty) reps = workout.reps;
    if (workout.rest.isNotEmpty) rest = workout.rest;
    time = _normalizeMetricValue(workout.time);
    if (time.isEmpty) {
      time = _normalizeMetricValue(workout.duration);
    }
    distance = _normalizeMetricValue(workout.distance);
    speed = _normalizeMetricValue(workout.speed);
    incline = _normalizeMetricValue(workout.incline);
    isCardioWorkout =
        workout.workoutType.toLowerCase() == 'cardio' ||
        time.isNotEmpty ||
        distance.isNotEmpty ||
        speed.isNotEmpty ||
        incline.isNotEmpty;

    if (workout.muscleGroups.isNotEmpty) {
      muscleTags = {
        for (final entry in workout.muscleGroups.asMap().entries)
          entry.value.name: entry.key == 0,
      };
    }

    if (workout.description.trim().isNotEmpty) {
      steps = <String>[workout.description.trim()];
    }

    if (workout.uses.isNotEmpty) {
      steps = <String>[
        if (workout.description.trim().isNotEmpty) workout.description.trim(),
        ...workout.uses.map((use) => 'Best for ${use.toString()}'),
      ];
    }
  }

  Future<void> _startWorkoutLog() async {
    if (workoutId <= 0) {
      AppLoadingService.showError(
        'Start Failed',
        'Workout information is missing.',
      );
      return;
    }

    isStartingWorkout.value = true;

    try {
      debugPrint(
        'Add to workout tapped: workoutId=$workoutId, title=$exerciseName',
      );

      // The active-session endpoint stores logged sets, but does not accept
      // the workout detail's recommended sets/reps template. Keep the typed
      // template available for the Logging tab before changing tabs.
      WorkoutLoggingPresetStore.shared.save(
        WorkoutLoggingPreset.fromDetail(
          exerciseId: workoutId,
          title: exerciseName,
          sets: sets,
          reps: reps,
          kg: kg,
          tags: muscleGroup,
          isCardio: isCardioWorkout || category.toLowerCase() == 'cardio',
        ),
      );

      try {
        final session = await _logginApiService.addExerciseToSession(
          exerciseId: workoutId,
          targetTimeSeconds: 45,
        );
        debugPrint(
          'Add to workout response session: hasActive=${session.hasActiveSession}, id=${session.id}',
        );
      } catch (e) {
        debugPrint('addExerciseToSession error (will proceed to logging): $e');
        // Fallback to legacy startWorkoutLog if active endpoint is unavailable
        try {
          await _sessionApiService.startWorkoutLog(workoutId);
        } catch (_) {}
      }

      // ── Trigger auto-refresh of Logging screen ──
      if (Get.isRegistered<LoggingController>()) {
        Get.find<LoggingController>().loadActiveSession(showLoading: false);
      }

      AppLoadingService.showSuccess(
        'Added to Workout',
        '$exerciseName added to your workout log!',
      );

      // If user came from bottom navigation, switch to Log tab (Tab 2)
      if (Get.isRegistered<BottomNavigationController>()) {
        final navController = Get.find<BottomNavigationController>();
        navController.changeTab(2);
        // Pop back to root of bottom nav if ExerciseDetail was pushed on top
        Get.until(
          (route) =>
              route.settings.name == AppRoute.getBottomNavigationScreen() ||
              route.isFirst,
        );
      } else {
        Get.toNamed(
          AppRoute.getLoggingScreen(),
          arguments: <String, dynamic>{
            'exercise_id': workoutId,
            'title': exerciseName,
            'tags': muscleGroup,
            'sets': sets,
            'reps': reps,
            'rest': rest,
            'time': time,
            'distance': distance,
            'speed': speed,
            'incline': incline,
            'kg': kg,
            'is_cardio': isCardioWorkout || category.toLowerCase() == 'cardio',
          },
        );
      }
    } on AuthException catch (error) {
      debugPrint('Start workout auth error: ${error.message}');
      AppLoadingService.showError('Start Failed', error.message);
    } catch (error) {
      debugPrint('Start workout unexpected error: $error');
      AppLoadingService.showError(
        'Start Failed',
        'Something went wrong. Please try again.',
      );
    } finally {
      isStartingWorkout.value = false;
    }
  }

  String _normalizeMetricValue(dynamic value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty || text == 'null') {
      return '';
    }
    if (text == '0' || text == '0.0') {
      return '';
    }
    return text;
  }
}

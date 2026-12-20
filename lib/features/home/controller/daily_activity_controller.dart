import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/features/progress/model/progress_summary_model.dart';
import 'package:hawiisaac/features/progress/services/progress_api_service.dart';

class DailyActivityController extends GetxController {
  DailyActivityController({ProgressApiService? apiService})
      : _apiService = apiService ?? ProgressApiService();

  final ProgressApiService _apiService;

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final Rxn<ProgressSummaryResponse> summaryResponse =
      Rxn<ProgressSummaryResponse>();

  int get caloriesBurned => summaryResponse.value?.summary.caloriesBurned ?? 0;
  int get activeMinutes =>
      summaryResponse.value?.summary.totalDurationMinutes ?? 0;
  int get workoutsCompleted =>
      summaryResponse.value?.summary.workoutsCount ?? 0;
  String get dateDisplay =>
      summaryResponse.value?.dateRange.display.isNotEmpty == true
          ? summaryResponse.value!.dateRange.display
          : 'Today';
  List<DailyActivityItem> get activities =>
      summaryResponse.value?.activities ?? const [];

  @override
  void onInit() {
    super.onInit();
    loadTodayActivity();
  }

  Future<void> loadTodayActivity() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await _apiService.getProgressSummary(period: 'today');
      summaryResponse.value = res;
    } catch (e) {
      debugPrint('[DailyActivityController] error: $e');
      errorMessage.value = 'Unable to load today\'s activity right now.';
    } finally {
      isLoading.value = false;
    }
  }
}

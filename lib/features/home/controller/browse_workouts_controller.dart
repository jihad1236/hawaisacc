import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:hawiisaac/features/home/model/browse_workout_item.dart';
import 'package:hawiisaac/features/home/services/browse_workouts_api_service.dart';

class BrowseWorkoutFilter {
  const BrowseWorkoutFilter({required this.label, required this.value});

  final String label;
  final String value;
}

class BrowseWorkoutsController extends GetxController {
  final BrowseWorkoutsApiService _apiService = BrowseWorkoutsApiService();

  final filters = const [
    BrowseWorkoutFilter(label: 'Upper Body', value: 'upper_body'),
    BrowseWorkoutFilter(label: 'Lower Body', value: 'lower_body'),
    BrowseWorkoutFilter(label: 'Core', value: 'core'),
  ];

  final RxList<BrowseWorkoutItem> workouts = <BrowseWorkoutItem>[].obs;
  final RxInt selectedFilterIndex = 0.obs;
  final RxString selectedCategory = 'All'.obs;
  final RxBool isLoading = true.obs;
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = false.obs;
  final RxInt currentPage = 1.obs;
  final RxInt totalPages = 1.obs;
  final RxInt totalCount = 0.obs;
  final RxString errorMessage = ''.obs;
  int _requestId = 0;
  static const int _pageSize = 20;

  BrowseWorkoutFilter get selectedFilter => filters[selectedFilterIndex.value];

  List<BrowseWorkoutItem> get regionWorkouts {
    final targetRegion = selectedFilter.value.toLowerCase();
    return workouts
        .where((w) {
          final region = w.bodyRegion.trim().toLowerCase();
          return region.isEmpty || region == targetRegion;
        })
        .toList(growable: false);
  }

  List<String> get availableCategories {
    final seen = <String>{};
    final categories = <String>['All'];
    for (final w in regionWorkouts) {
      final part = w.bodyPart.trim();
      if (part.isNotEmpty && seen.add(part)) {
        categories.add(part);
      }
    }
    return categories;
  }

  List<BrowseWorkoutItem> get filteredWorkouts {
    final base = regionWorkouts;
    final cat = selectedCategory.value;
    if (cat == 'All') return base;
    return base
        .where((w) => w.bodyPart.trim().toLowerCase() == cat.toLowerCase())
        .toList(growable: false);
  }

  @override
  void onInit() {
    super.onInit();
    fetchWorkouts();
  }

  Future<void> selectFilter(int index) async {
    if (index == selectedFilterIndex.value) return;
    selectedFilterIndex.value = index;
    selectedCategory.value = 'All';
    await fetchWorkouts();
  }

  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  Future<void> refreshWorkouts() => fetchWorkouts();

  Future<void> fetchWorkouts() async {
    final requestId = ++_requestId;
    isLoading.value = true;
    isLoadingMore.value = false;
    hasMore.value = false;
    currentPage.value = 1;
    totalPages.value = 1;
    totalCount.value = 0;
    errorMessage.value = '';
    workouts.clear();

    try {
      final result = await _apiService.getWorkoutsPage(
        region: selectedFilter.value,
        page: 1,
        pageSize: _pageSize,
      );
      if (requestId != _requestId) return;
      workouts.assignAll(result.items);
      currentPage.value = result.page;
      totalPages.value = result.totalPages;
      totalCount.value = result.totalCount;
      hasMore.value = result.hasMore;
    } catch (error) {
      if (requestId != _requestId) return;
      debugPrint('[BrowseWorkoutsController] Error: $error');
      errorMessage.value =
          'Unable to load workouts. Please check your connection and try again.';
    } finally {
      if (requestId == _requestId) {
        isLoading.value = false;
      }
    }
  }

  Future<void> loadMoreWorkouts() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value) return;

    final requestId = _requestId;
    final nextPage = currentPage.value + 1;
    isLoadingMore.value = true;

    try {
      final result = await _apiService.getWorkoutsPage(
        region: selectedFilter.value,
        page: nextPage,
        pageSize: _pageSize,
      );
      if (requestId != _requestId) return;
      final existingIds = workouts.map((w) => w.id).toSet();
      final newItems = result.items.where((w) => !existingIds.contains(w.id));
      workouts.addAll(newItems);
      currentPage.value = result.page;
      totalPages.value = result.totalPages;
      totalCount.value = result.totalCount;
      hasMore.value = result.hasMore;
    } catch (error) {
      debugPrint('[BrowseWorkoutsController] LoadMore error: $error');
    } finally {
      if (requestId == _requestId) {
        isLoadingMore.value = false;
      }
    }
  }
}

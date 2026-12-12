import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hawiisaac/core/apiendpoint/apiendpoint.dart';
import 'package:hawiisaac/core/services/storage_service.dart';
import 'package:hawiisaac/features/authentication/services/auth_api_client.dart';
import 'package:hawiisaac/features/home/model/browse_workout_item.dart';

class BrowseWorkoutsApiService {
  BrowseWorkoutsApiService({AuthApiClient? apiClient})
    : _apiClient = apiClient ?? const AuthApiClient();

  final AuthApiClient _apiClient;

  Future<List<BrowseWorkoutItem>> getWorkouts({
    String region = 'all',
    int page = 1,
    int pageSize = 100,
    bool fetchAllPages = true,
  }) async {
    final normalizedRegion = region == 'all' ? null : region;
    final items = <BrowseWorkoutItem>[];
    var currentPage = page;

    while (true) {
      final url = ApiEndpoint.browseWorkouts(
        bodyRegion: normalizedRegion,
        page: currentPage,
        pageSize: pageSize,
      );
      debugPrint(
        '[API HIT][GET] /workouts/ browse region=$region page=$currentPage -> $url',
      );

      final dynamic data = await _apiClient.requestJson(
        method: 'GET',
        url: url,
        headers: _authHeaders,
        logLabel: 'Get Browse Workouts (p$currentPage)',
        showDebugLog: true,
      );

      final rawItems = data is List
          ? data
          : (data is Map ? data['results'] : const <dynamic>[]);
      if (rawItems is List) {
        items.addAll(
          rawItems.whereType<Map>().map(
            (item) =>
                BrowseWorkoutItem.fromJson(Map<String, dynamic>.from(item)),
          ),
        );
      }

      if (!fetchAllPages || data is! Map) break;
      final totalPages =
          int.tryParse(data['total_pages']?.toString() ?? '') ?? 1;
      final hasNext = data['next'] != null && currentPage < totalPages;
      if (!hasNext) break;
      currentPage++;
    }

    debugPrint('Get Browse Workouts parsed total count=${items.length}');
    return List<BrowseWorkoutItem>.unmodifiable(items);
  }

  Map<String, String> get _authHeaders {
    if (!StorageService.hasAccessToken) {
      return const <String, String>{};
    }

    return <String, String>{
      HttpHeaders.authorizationHeader: 'Bearer ${StorageService.accessToken}',
    };
  }
}

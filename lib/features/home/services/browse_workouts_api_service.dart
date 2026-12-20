import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hawiisaac/core/apiendpoint/apiendpoint.dart';
import 'package:hawiisaac/core/services/storage_service.dart';
import 'package:hawiisaac/features/authentication/services/auth_api_client.dart';
import 'package:hawiisaac/features/home/model/browse_workout_item.dart';

class BrowseWorkoutsPage {
  const BrowseWorkoutsPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalCount,
    required this.hasMore,
  });

  final List<BrowseWorkoutItem> items;
  final int page;
  final int totalPages;
  final int totalCount;
  final bool hasMore;
}

class BrowseWorkoutsApiService {
  BrowseWorkoutsApiService({AuthApiClient? apiClient})
    : _apiClient = apiClient ?? const AuthApiClient();

  final AuthApiClient _apiClient;

  Future<BrowseWorkoutsPage> getWorkoutsPage({
    String region = 'all',
    int page = 1,
    int pageSize = 20,
  }) async {
    final normalizedRegion = region == 'all' ? null : region;
    final url = ApiEndpoint.browseWorkouts(
      bodyRegion: normalizedRegion,
      page: page,
      pageSize: pageSize,
    );
    debugPrint(
      '[API HIT][GET] /fittrack/workouts/ browse region=$region page=$page pageSize=$pageSize -> $url',
    );

    final dynamic data = await _apiClient.requestJson(
      method: 'GET',
      url: url,
      headers: _authHeaders,
      logLabel: 'Get Browse Workouts (p$page)',
      showDebugLog: true,
    );

    final rawItems = data is List
        ? data
        : (data is Map ? data['results'] : const <dynamic>[]);
    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map(
                (item) =>
                    BrowseWorkoutItem.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList(growable: false)
        : const <BrowseWorkoutItem>[];

    if (data is Map) {
      final currentPage =
          int.tryParse(data['page']?.toString() ?? '') ?? page;
      final totalPages =
          int.tryParse(data['total_pages']?.toString() ?? '') ?? 1;
      final totalCount =
          int.tryParse(
            (data['total_count'] ?? data['count'])?.toString() ?? '',
          ) ??
          items.length;
      final hasMore = data['next'] != null && currentPage < totalPages;
      return BrowseWorkoutsPage(
        items: items,
        page: currentPage,
        totalPages: totalPages,
        totalCount: totalCount,
        hasMore: hasMore,
      );
    }

    return BrowseWorkoutsPage(
      items: items,
      page: page,
      totalPages: 1,
      totalCount: items.length,
      hasMore: false,
    );
  }

  Future<List<BrowseWorkoutItem>> getWorkouts({
    String region = 'all',
    int page = 1,
    int pageSize = 20,
  }) async {
    final result = await getWorkoutsPage(
      region: region,
      page: page,
      pageSize: pageSize,
    );
    return result.items;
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

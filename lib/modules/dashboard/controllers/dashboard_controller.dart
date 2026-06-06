import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/models/job_model.dart';
import '../../../data/repositories/job_repository.dart';

/// Dashboard controller — the single source of truth for all job-listing state.
///
/// Every field is reactive; the UI rebuilds only the widgets that observe
/// a changed [Rx] variable, never the entire subtree.
class DashboardController extends GetxController {
  DashboardController({required JobRepository jobRepository})
      : _jobRepository = jobRepository;

  final JobRepository _jobRepository;
  final GetStorage _storage = GetStorage();

  // ── Reactive State ──────────────────────────────────────────────────────────

  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchQuery = ''.obs;

  final RxList<JobModel> jobs = <JobModel>[].obs;
  final RxList<JobModel> filteredJobs = <JobModel>[].obs;
  final RxSet<String> bookmarks = <String>{}.obs;

  // ── Lifecycle ────────────────────────────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    _loadBookmarks();

    // Debounced reactive search — triggers [_applyFilter] 350 ms after
    // the user stops typing, without any manual TextEditingController fuss.
    debounce(
      searchQuery,
      (_) => _applyFilter(),
      time: const Duration(milliseconds: 350),
    );

    fetchJobs();
  }

  // ── Public API ──────────────────────────────────────────────────────────────

  /// Initial load and manual retry entry point.
  Future<void> fetchJobs() async {
    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';

    try {
      final result = await _jobRepository.getJobs();
      jobs.assignAll(result);
      _applyFilter();
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// Called by [RefreshIndicator] — silently reloads without the full
  /// loading-state treatment so the list stays visible during refresh.
  Future<void> refreshJobs() async {
    hasError.value = false;
    try {
      final result = await _jobRepository.getJobs();
      jobs.assignAll(result);
      _applyFilter();
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
    }
  }

  /// Updates [searchQuery]; the debounce listener calls [_applyFilter].
  void onSearchChanged(String query) {
    searchQuery.value = query.trim().toLowerCase();
  }

  /// Public method as required by spec — delegates to [onSearchChanged].
  /// Call this to programmatically trigger a filter pass with a new query.
  void filterJobs(String query) => onSearchChanged(query);

  /// Clears the active search query.
  void clearSearch() {
    searchQuery.value = '';
    _applyFilter();
  }

  /// Toggles bookmark state for the given job [slug] and persists to storage.
  void toggleBookmark(String slug) {
    if (bookmarks.contains(slug)) {
      bookmarks.remove(slug);
      Get.snackbar(
        'Bookmark Removed',
        'Job removed from your saved list.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(AppConstants.spacing16),
        borderRadius: AppConstants.radiusLarge,
      );
    } else {
      bookmarks.add(slug);
      Get.snackbar(
        'Bookmark Saved',
        'Job added to your saved list.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(AppConstants.spacing16),
        borderRadius: AppConstants.radiusLarge,
      );
    }
    _persistBookmarks();
  }

  /// Convenience predicate used by the card widget.
  bool isBookmarked(String slug) => bookmarks.contains(slug);

  /// Alias for [fetchJobs] used by the error-view retry button.
  Future<void> retry() => fetchJobs();

  // ── Private Helpers ─────────────────────────────────────────────────────────

  void _applyFilter() {
    final q = searchQuery.value;
    if (q.isEmpty) {
      filteredJobs.assignAll(jobs);
      return;
    }
    filteredJobs.assignAll(
      jobs.where((job) {
        return job.title.toLowerCase().contains(q) ||
            job.companyName.toLowerCase().contains(q) ||
            job.location.toLowerCase().contains(q);
      }).toList(),
    );
  }

  void _loadBookmarks() {
    final stored = _storage.read<List<dynamic>>(AppConstants.bookmarksKey);
    if (stored != null) {
      bookmarks.addAll(stored.cast<String>());
    }
  }

  void _persistBookmarks() {
    _storage.write(AppConstants.bookmarksKey, bookmarks.toList());
  }
}

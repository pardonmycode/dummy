import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/features/dashboard/ui/views/providers.dart';

/// Pagination provider for large dashboards.
/// Loads widgets in batches to improve performance.
final paginationStateProvider =
    StateNotifierProvider<PaginationNotifier, PaginationState>((ref) {
  return PaginationNotifier(ref);
});

class PaginationState {
  final int pageSize;
  final int currentPage;
  final bool isLoading;
  final bool hasMore;

  const PaginationState({
    this.pageSize = 12,
    this.currentPage = 0,
    this.isLoading = false,
    this.hasMore = true,
  });

  PaginationState copyWith({
    int? pageSize,
    int? currentPage,
    bool? isLoading,
    bool? hasMore,
  }) {
    return PaginationState(
      pageSize: pageSize ?? this.pageSize,
      currentPage: currentPage ?? this.currentPage,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class PaginationNotifier extends StateNotifier<PaginationState> {
  final Ref ref;

  PaginationNotifier(this.ref) : super(const PaginationState());

  void nextPage() {
    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true, currentPage: state.currentPage + 1);

    // Check if there are more widgets to load
    final allWidgets = ref.read(dashboardWidgetsProvider);
    final loadedCount = (state.currentPage + 1) * state.pageSize;

    if (loadedCount >= allWidgets.length) {
      state = state.copyWith(isLoading: false, hasMore: false);
    } else {
      state = state.copyWith(isLoading: false);
    }
  }

  void reset() {
    state = const PaginationState();
  }

  /// Get the subset of widgets for the current page.
  List getPaginatedWidgets() {
    final allWidgets = ref.read(dashboardWidgetsProvider);
    final start = state.currentPage * state.pageSize;
    final end = (start + state.pageSize).clamp(0, allWidgets.length);

    if (start >= allWidgets.length) {
      return [];
    }

    return allWidgets.sublist(start, end);
  }
}
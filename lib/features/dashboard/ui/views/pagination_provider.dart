import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:widgetly/features/dashboard/application/dashboard_notifier.dart';
import 'package:widgetly/features/widgets/framework/widget_instance.dart';

/// Pagination state tracks the count of visible widgets.
class PaginationState {
  final int visibleCount;
  final int pageSize;

  const PaginationState({
    this.visibleCount = 12,
    this.pageSize = 12,
  });
}

/// Pagination notifier that increments the visible widget count.
class PaginationNotifier extends StateNotifier<PaginationState> {
  PaginationNotifier() : super(const PaginationState());

  void loadMore() {
    state = PaginationState(
      visibleCount: state.visibleCount + state.pageSize,
      pageSize: state.pageSize,
    );
  }

  void reset() {
    state = const PaginationState();
  }
}

/// Provider for pagination state.
final paginationStateProvider =
    StateNotifierProvider<PaginationNotifier, PaginationState>((ref) {
  return PaginationNotifier();
});

/// Provider for the list of widgets to display (up to the visible count).
final visibleWidgetsProvider = Provider<List<WidgetInstance>>((ref) {
  final dashboardState = ref.watch(dashboardWidgetsProvider);
  final allWidgets = dashboardState.value?.widgets ?? [];
  final pagination = ref.watch(paginationStateProvider);
  final count = pagination.visibleCount.clamp(0, allWidgets.length);
  return allWidgets.sublist(0, count);
});

/// Provider indicating whether there are more widgets to load.
final hasMoreWidgetsProvider = Provider<bool>((ref) {
  final dashboardState = ref.watch(dashboardWidgetsProvider);
  final allWidgets = dashboardState.value?.widgets ?? [];
  final pagination = ref.watch(paginationStateProvider);
  return allWidgets.length > pagination.visibleCount;
});
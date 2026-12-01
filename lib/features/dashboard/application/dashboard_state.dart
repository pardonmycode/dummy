import 'package:widgetly/features/widgets/framework/widget_instance.dart';

/// The widgets on the dashboard and their undo/redo history. Immutable.
class DashboardState {
  static const maxUndo = 50;

  final List<WidgetInstance> widgets;
  final List<List<WidgetInstance>> _undo;
  final List<List<WidgetInstance>> _redo;

  const DashboardState({required this.widgets})
      : _undo = const [],
        _redo = const [];

  const DashboardState._(this.widgets, this._undo, this._redo);

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  /// Replaces the widgets. The current ones can be restored with [undo].
  DashboardState change(List<WidgetInstance> next) {
    final history = [..._undo, widgets];
    return DashboardState._(
      next,
      history.length > maxUndo ? history.sublist(1) : history,
      const [],
    );
  }

  DashboardState undo() {
    if (!canUndo) return this;
    return DashboardState._(
      _undo.last,
      _undo.sublist(0, _undo.length - 1),
      [..._redo, widgets],
    );
  }

  DashboardState redo() {
    if (!canRedo) return this;
    return DashboardState._(
      _redo.last,
      [..._undo, widgets],
      _redo.sublist(0, _redo.length - 1),
    );
  }
}

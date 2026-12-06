import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:widgetly/features/dashboard/data/dashboard_owner.dart';
import 'package:widgetly/features/widgets/core/widget_instance.dart';

/// The key of the synced dashboard on the backend.
const syncedDashboardKey = 'default';
const _syncedDashboardName = 'Mein Dashboard';

/// What the backend needs to merge this device's dashboard with the others
/// (see backend/app/sync_merge.py):
///
/// - when each widget last changed ([updatedAt]),
/// - which widgets were deleted and when ([deleted], the tombstones),
/// - when the order last changed ([orderUpdatedAt]),
/// - which widgets are untouched defaults ([provisional]).
///
/// Kept apart from [WidgetInstance], so the layout and its undo history stay
/// as they are. Immutable.
@immutable
class SyncMetadata {
  /// The backend forgets tombstones after this time, so the app does too.
  static const tombstoneLifetime = Duration(days: 90);

  const SyncMetadata({
    this.updatedAt = const {},
    this.deleted = const {},
    this.orderUpdatedAt,
    this.provisional = const {},
  });

  final Map<String, DateTime> updatedAt;
  final Map<String, DateTime> deleted;
  final DateTime? orderUpdatedAt;

  /// Default widgets of a fresh install the user has not touched. The
  /// backend only takes them if the synced dashboard is still empty, so a
  /// new device does not add its defaults to an existing dashboard.
  final Set<String> provisional;

  /// Stamps everything that differs between [previous] and [next] with
  /// [now]: changed and new widgets, deleted ones (as tombstones), and the
  /// order if widgets moved. Works the same for undo and redo.
  SyncMetadata recordChange(
    List<WidgetInstance> previous,
    List<WidgetInstance> next,
    DateTime now,
  ) {
    final before = {for (final widget in previous) widget.id: widget};
    final nextIds = {for (final widget in next) widget.id};
    final updatedAt = {...this.updatedAt};
    final deleted = {...this.deleted};
    final provisional = {...this.provisional};

    for (final widget in next) {
      if (before[widget.id] == widget) continue;
      updatedAt[widget.id] = now;
      deleted.remove(widget.id);
      provisional.remove(widget.id);
    }
    for (final id in before.keys) {
      if (nextIds.contains(id)) continue;
      updatedAt.remove(id);
      // The backend never saw an untouched default, so no tombstone
      if (!provisional.remove(id)) deleted[id] = now;
    }
    // Without syncs the backend never prunes them for us
    final cutoff = now.subtract(tombstoneLifetime);
    deleted.removeWhere((_, stamp) => stamp.isBefore(cutoff));
    return SyncMetadata(
      updatedAt: updatedAt,
      deleted: deleted,
      orderUpdatedAt: _reordered(previous, next) ? now : orderUpdatedAt,
      provisional: provisional,
    );
  }

  /// Whether [next] is more than [previous] minus removed widgets plus new
  /// ones at the end (which is what adding and deleting do).
  static bool _reordered(
    List<WidgetInstance> previous,
    List<WidgetInstance> next,
  ) {
    final nextIds = [for (final widget in next) widget.id];
    final previousIds = {for (final widget in previous) widget.id};
    final expected = [
      for (final widget in previous)
        if (nextIds.contains(widget.id)) widget.id,
      for (final id in nextIds)
        if (!previousIds.contains(id)) id,
    ];
    return !listEquals(expected, nextIds);
  }

  /// The dashboard as POST /dashboard/sync expects it.
  Map<String, dynamic> toSyncRequest(
    List<WidgetInstance> widgets,
    DateTime now,
  ) {
    final cutoff = now.subtract(tombstoneLifetime);
    return {
      'sync_key': syncedDashboardKey,
      'name': _syncedDashboardName,
      'widgets': [
        for (final widget in widgets)
          {
            ...widget.toJson(),
            if (provisional.contains(widget.id)) 'provisional': true,
            if (updatedAt[widget.id] case final stamp?)
              'updatedAt': _format(stamp),
          },
        for (final MapEntry(key: id, value: stamp) in deleted.entries)
          if (stamp.isAfter(cutoff))
            {'id': id, 'deleted': true, 'updatedAt': _format(stamp)},
      ],
      if (orderUpdatedAt case final stamp?) 'orderUpdatedAt': _format(stamp),
    };
  }

  /// Takes over the merged dashboard from the backend. Returns the widgets
  /// to show and the metadata that goes with them. Nothing is provisional
  /// afterwards: the backend either took the defaults or replaced them.
  (List<WidgetInstance>, SyncMetadata) applyMerged(
    Map<String, dynamic> merged,
  ) {
    final widgets = <WidgetInstance>[];
    final updatedAt = <String, DateTime>{};
    final deleted = <String, DateTime>{};
    for (final raw in merged['widgets'] as List? ?? const []) {
      if (raw is! Map) continue;
      final entry = Map<String, dynamic>.from(raw);
      final id = entry['id'];
      if (id is! String || id.isEmpty) continue;
      final stamp = _parse(entry.remove('updatedAt'));
      if (entry['deleted'] == true) {
        if (stamp != null) deleted[id] = stamp;
        continue;
      }
      try {
        widgets.add(WidgetInstance.fromJson(entry));
      } on Object catch (e) {
        debugPrint('[Sync] Skipping widget $id: $e');
        continue;
      }
      if (stamp != null) updatedAt[id] = stamp;
    }
    return (
      widgets,
      SyncMetadata(
        updatedAt: updatedAt,
        deleted: deleted,
        orderUpdatedAt: _parse(merged['orderUpdatedAt']),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'updatedAt': updatedAt.map((id, stamp) => MapEntry(id, _format(stamp))),
    'deleted': deleted.map((id, stamp) => MapEntry(id, _format(stamp))),
    if (orderUpdatedAt case final stamp?) 'orderUpdatedAt': _format(stamp),
    'provisional': provisional.toList(),
  };

  factory SyncMetadata.fromJson(Map<String, dynamic> json) {
    Map<String, DateTime> stamps(Object? raw) => {
      if (raw is Map)
        for (final MapEntry(:key, :value) in raw.entries)
          '$key': ?_parse(value),
    };
    return SyncMetadata(
      updatedAt: stamps(json['updatedAt']),
      deleted: stamps(json['deleted']),
      orderUpdatedAt: _parse(json['orderUpdatedAt']),
      provisional: {
        for (final id in json['provisional'] as List? ?? const []) '$id',
      },
    );
  }

  static String _format(DateTime stamp) => stamp.toUtc().toIso8601String();

  static DateTime? _parse(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}

/// Stores the [SyncMetadata] of the dashboard on the device, separately for
/// each [owner].
class SyncMetadataStore {
  SyncMetadataStore({this.owner = DashboardOwner.nobody});

  static const _key = 'dashboard_sync_meta';

  final DashboardOwner owner;

  Future<SyncMetadata> load() async {
    final prefs = await SharedPreferences.getInstance();
    final json = await owner.read(prefs, _key);
    if (json == null) return const SyncMetadata();
    try {
      return SyncMetadata.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } on Object catch (e) {
      debugPrint('[Sync] Unreadable sync metadata, starting fresh: $e');
      return const SyncMetadata();
    }
  }

  Future<void> save(SyncMetadata metadata) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(owner.keyFor(_key), jsonEncode(metadata.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(owner.keyFor(_key));
  }
}

final syncMetadataStoreProvider = Provider<SyncMetadataStore>(
  (ref) => SyncMetadataStore(
    owner: ref.watch(dashboardOwnerProvider).value ?? DashboardOwner.nobody,
  ),
);

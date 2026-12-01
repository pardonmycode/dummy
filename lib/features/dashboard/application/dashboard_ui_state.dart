import 'package:flutter_riverpod/flutter_riverpod.dart';

class IsEditingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() {
    state = !state;
  }
}

class IsSyncingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setSyncing(bool value) {
    state = value;
  }
}

final isEditingProvider =
    NotifierProvider<IsEditingNotifier, bool>(IsEditingNotifier.new);
final isSyncingProvider =
    NotifierProvider<IsSyncingNotifier, bool>(IsSyncingNotifier.new);

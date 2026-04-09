import 'dart:async';

import 'package:ecocollect/models/report_draft.dart';
import 'package:ecocollect/services/prefs_store.dart';
import 'package:ecocollect/state/connectivity_provider.dart';
import 'package:ecocollect/state/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class ReportQueueState {
  const ReportQueueState({
    required this.items,
    required this.syncing,
    required this.loaded,
  });

  final List<ReportDraft> items;
  final bool syncing;
  final bool loaded;

  ReportQueueState copyWith({List<ReportDraft>? items, bool? syncing, bool? loaded}) {
    return ReportQueueState(
      items: items ?? this.items,
      syncing: syncing ?? this.syncing,
      loaded: loaded ?? this.loaded,
    );
  }

  static const defaults = ReportQueueState(items: <ReportDraft>[], syncing: false, loaded: false);
}

class ReportQueueNotifier extends StateNotifier<ReportQueueState> {
  ReportQueueNotifier(this._store, this._ref) : super(ReportQueueState.defaults) {
    _load();
  }

  final PrefsStore _store;
  final Ref _ref;
  Timer? _syncTimer;

  Future<void> _load() async {
    final raw = await _store.readReportQueue();
    if (raw == null) {
      state = state.copyWith(loaded: true);
      return;
    }

    final drafts = <ReportDraft>[];
    for (final e in raw) {
      if (e is Map<String, dynamic>) {
        drafts.add(ReportDraft.fromJson(e));
      } else if (e is Map) {
        drafts.add(ReportDraft.fromJson(e.map((k, v) => MapEntry('$k', v))));
      }
    }
    state = state.copyWith(items: drafts, loaded: true);
  }

  Future<void> _persist() async {
    await _store.writeReportQueue(state.items.map((e) => e.toJson()).toList());
  }

  Future<void> enqueue({
    required String description,
    required ReportLocationMode locationMode,
    required String locationText,
    required List<String> photoPaths,
  }) async {
    final id = const Uuid().v4();
    final draft = ReportDraft(
      id: id,
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
      description: description,
      locationMode: locationMode,
      locationText: locationText,
      photoPaths: photoPaths,
    );

    state = state.copyWith(items: [draft, ...state.items]);
    await _persist();
  }

  Future<void> remove(String id) async {
    state = state.copyWith(items: state.items.where((e) => e.id != id).toList());
    await _persist();
  }

  /// Tries to sync queue when back online.
  /// This is a prototype: it simulates successful server submission.
  Future<void> trySync() async {
    _syncTimer?.cancel();

    final isOffline = _ref.read(isOfflineProvider);
    final offlineSync = _ref.read(settingsProvider.select((s) => s.offlineSync));
    if (isOffline || !offlineSync) return;
    if (state.items.isEmpty) return;
    if (state.syncing) return;

    state = state.copyWith(syncing: true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    state = state.copyWith(items: <ReportDraft>[], syncing: false);
    await _persist();
  }

  /// Schedule a sync shortly (debounced).
  void scheduleSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer(const Duration(milliseconds: 650), () {
      unawaited(trySync());
    });
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    super.dispose();
  }
}

final reportQueueProvider = StateNotifierProvider<ReportQueueNotifier, ReportQueueState>((ref) {
  final store = ref.watch(prefsStoreProvider);
  return ReportQueueNotifier(store, ref);
});


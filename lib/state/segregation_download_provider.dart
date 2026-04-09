import 'package:ecocollect/services/prefs_store.dart';
import 'package:ecocollect/state/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SegregationDownloadState {
  const SegregationDownloadState({required this.downloaded, required this.loaded});

  final Set<String> downloaded;
  final bool loaded;

  SegregationDownloadState copyWith({Set<String>? downloaded, bool? loaded}) {
    return SegregationDownloadState(
      downloaded: downloaded ?? this.downloaded,
      loaded: loaded ?? this.loaded,
    );
  }

  static const defaults = SegregationDownloadState(downloaded: <String>{}, loaded: false);
}

class SegregationDownloadNotifier extends StateNotifier<SegregationDownloadState> {
  SegregationDownloadNotifier(this._store) : super(SegregationDownloadState.defaults) {
    _load();
  }

  final PrefsStore _store;

  Future<void> _load() async {
    final raw = await _store.readSegDownloaded();
    if (raw == null) {
      state = state.copyWith(loaded: true);
      return;
    }
    state = state.copyWith(
      downloaded: raw.whereType<String>().toSet(),
      loaded: true,
    );
  }

  Future<void> _persist() async {
    await _store.writeSegDownloaded(state.downloaded.toList());
  }

  Future<void> markDownloaded(String categoryKey) async {
    final next = {...state.downloaded, categoryKey};
    state = state.copyWith(downloaded: next);
    await _persist();
  }
}

final segregationDownloadProvider =
    StateNotifierProvider<SegregationDownloadNotifier, SegregationDownloadState>((ref) {
  final store = ref.watch(prefsStoreProvider);
  return SegregationDownloadNotifier(store);
});


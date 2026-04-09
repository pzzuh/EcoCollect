import 'package:ecocollect/services/prefs_store.dart';
import 'package:ecocollect/state/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RewardsState {
  const RewardsState({required this.points, required this.loaded});

  final int points;
  final bool loaded;

  RewardsState copyWith({int? points, bool? loaded}) =>
      RewardsState(points: points ?? this.points, loaded: loaded ?? this.loaded);

  Map<String, dynamic> toJson() => {'points': points};

  static RewardsState fromJson(Map<String, dynamic> json) {
    final v = json['points'];
    return RewardsState(points: v is int ? v : 1250, loaded: true);
  }

  static const defaults = RewardsState(points: 1250, loaded: false);
}

class RewardsNotifier extends StateNotifier<RewardsState> {
  RewardsNotifier(this._store) : super(RewardsState.defaults) {
    _load();
  }

  final PrefsStore _store;

  Future<void> _load() async {
    final json = await _store.readRewards();
    if (json == null) {
      state = RewardsState.defaults.copyWith(loaded: true);
      return;
    }
    state = RewardsState.fromJson(json);
  }

  Future<void> _persist() => _store.writeRewards(state.toJson());

  Future<bool> tryRedeem(int cost) async {
    if (state.points < cost) return false;
    state = state.copyWith(points: state.points - cost);
    await _persist();
    return true;
  }

  Future<void> addPoints(int delta) async {
    state = state.copyWith(points: state.points + delta);
    await _persist();
  }
}

final rewardsProvider = StateNotifierProvider<RewardsNotifier, RewardsState>((ref) {
  final store = ref.watch(prefsStoreProvider);
  return RewardsNotifier(store);
});


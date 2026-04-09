import 'package:ecocollect/services/prefs_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsState {
  const SettingsState({
    required this.pushNotifications,
    required this.smsReminders,
    required this.offlineSync,
    required this.smsNumber,
    required this.demoSimulateOffline,
    required this.loaded,
  });

  final bool pushNotifications;
  final bool smsReminders;
  final bool offlineSync;
  final String smsNumber;
  final bool demoSimulateOffline;
  final bool loaded;

  SettingsState copyWith({
    bool? pushNotifications,
    bool? smsReminders,
    bool? offlineSync,
    String? smsNumber,
    bool? demoSimulateOffline,
    bool? loaded,
  }) {
    return SettingsState(
      pushNotifications: pushNotifications ?? this.pushNotifications,
      smsReminders: smsReminders ?? this.smsReminders,
      offlineSync: offlineSync ?? this.offlineSync,
      smsNumber: smsNumber ?? this.smsNumber,
      demoSimulateOffline: demoSimulateOffline ?? this.demoSimulateOffline,
      loaded: loaded ?? this.loaded,
    );
  }

  Map<String, dynamic> toJson() => {
        'pushNotifications': pushNotifications,
        'smsReminders': smsReminders,
        'offlineSync': offlineSync,
        'smsNumber': smsNumber,
        'demoSimulateOffline': demoSimulateOffline,
      };

  static SettingsState fromJson(Map<String, dynamic> json) {
    bool b(String k, bool d) => (json[k] is bool) ? json[k] as bool : d;
    String s(String k, String d) => (json[k] is String) ? json[k] as String : d;
    return SettingsState(
      pushNotifications: b('pushNotifications', true),
      smsReminders: b('smsReminders', false),
      offlineSync: b('offlineSync', true),
      smsNumber: s('smsNumber', '+63 912 345 6789'),
      demoSimulateOffline: b('demoSimulateOffline', false),
      loaded: true,
    );
  }

  static const defaults = SettingsState(
    pushNotifications: true,
    smsReminders: false,
    offlineSync: true,
    smsNumber: '+63 912 345 6789',
    demoSimulateOffline: false,
    loaded: false,
  );
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier(this._store) : super(SettingsState.defaults) {
    _load();
  }

  final PrefsStore _store;

  Future<void> _load() async {
    final json = await _store.readSettings();
    if (json == null) {
      state = SettingsState.defaults.copyWith(loaded: true);
      return;
    }
    state = SettingsState.fromJson(json);
  }

  Future<void> _persist() => _store.writeSettings(state.toJson());

  Future<void> setPush(bool v) async {
    state = state.copyWith(pushNotifications: v);
    await _persist();
  }

  Future<void> setSmsReminders(bool v) async {
    state = state.copyWith(smsReminders: v);
    await _persist();
  }

  Future<void> setOfflineSync(bool v) async {
    state = state.copyWith(offlineSync: v);
    await _persist();
  }

  Future<void> setSmsNumber(String v) async {
    state = state.copyWith(smsNumber: v);
    await _persist();
  }

  Future<void> setDemoSimulateOffline(bool v) async {
    state = state.copyWith(demoSimulateOffline: v);
    await _persist();
  }
}

final prefsStoreProvider = Provider<PrefsStore>((ref) => const PrefsStore());

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final store = ref.watch(prefsStoreProvider);
  return SettingsNotifier(store);
});


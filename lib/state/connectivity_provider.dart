import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:ecocollect/state/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final connectivityStreamProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  final connectivity = Connectivity();
  return connectivity.onConnectivityChanged;
});

final isOfflineProvider = Provider<bool>((ref) {
  final demoOffline = ref.watch(settingsProvider.select((s) => s.demoSimulateOffline));
  if (demoOffline) return true;

  final asyncValue = ref.watch(connectivityStreamProvider);
  final results = asyncValue.valueOrNull;
  if (results == null) return false;
  return results.contains(ConnectivityResult.none);
});


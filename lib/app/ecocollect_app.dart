import 'package:ecocollect/app/router/app_router.dart';
import 'package:ecocollect/app/theme/app_theme.dart';
import 'package:ecocollect/state/connectivity_provider.dart';
import 'package:ecocollect/state/report_queue_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EcoCollectApp extends ConsumerStatefulWidget {
  const EcoCollectApp({super.key});

  @override
  ConsumerState<EcoCollectApp> createState() => _EcoCollectAppState();
}

class _EcoCollectAppState extends ConsumerState<EcoCollectApp> {
  ProviderSubscription<bool>? _offlineSub;

  @override
  void initState() {
    super.initState();

    _offlineSub = ref.listenManual<bool>(isOfflineProvider, (prev, next) {
      if (!next) {
        ref.read(reportQueueProvider.notifier).scheduleSync();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final offline = ref.read(isOfflineProvider);
      if (!offline) {
        ref.read(reportQueueProvider.notifier).scheduleSync();
      }
    });
  }

  @override
  void dispose() {
    _offlineSub?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'EcoCollect',
      theme: buildAppTheme(),
      routerConfig: buildRouter(ref: ref),
      debugShowCheckedModeBanner: false,
    );
  }
}


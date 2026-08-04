import 'dart:async';
import 'package:flutter/foundation.dart';
import 'live_backend_service.dart';

class LiveBackendProvider extends ChangeNotifier {
  LiveBackendProvider({LiveBackendService? service})
      : _service = service ?? LiveBackendService();

  final LiveBackendService _service;
  bool loading = false;
  String? error;
  Map<String, dynamic>? dashboard;
  Map<String, dynamic>? health;
  Map<String, dynamic>? notificationData;
  Map<String, dynamic>? replayData;
  Timer? _healthTimer;

  Future<T?> _run<T>(Future<T> Function() action) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      return await action();
    } catch (e) {
      error = e.toString();
      return null;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> loadCreatorDashboard({int? hostUserId}) async {
    dashboard = await _run(() => _service.creatorDashboard({
          if (hostUserId != null) 'host_user_id': hostUserId,
        }));
  }

  Future<void> loadNotifications({int page = 1}) async {
    notificationData = await _run(
      () => _service.notificationInbox({'page': page}),
    );
  }

  Future<void> loadReplay(int recordingId) async {
    replayData = await _run(
      () => _service.replay({'recording_id': recordingId}),
    );
  }

  Future<void> checkHealth() async {
    health = await _run(_service.productionHealth);
  }

  void startHealthPolling({Duration interval = const Duration(minutes: 2)}) {
    _healthTimer?.cancel();
    checkHealth();
    _healthTimer = Timer.periodic(interval, (_) => checkHealth());
  }

  void stopHealthPolling() {
    _healthTimer?.cancel();
    _healthTimer = null;
  }

  @override
  void dispose() {
    stopHealthPolling();
    super.dispose();
  }
}

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '/utils/utils.dart';

class AgoraService {
  AgoraService._();
  static final AgoraService instance = AgoraService._();

  RtcEngine? _engine;
  RtcEngine get engine => _engine!;

  bool _initialized = false;
  String? _initializedAppId;
  bool get isInitialized => _initialized;

  static String? liveAppId = "5c3948f24c6a4488a5e5edef2b648db2";

  Future<void> initEngine({String? appId}) async {
    final requestedAppId = (appId ?? liveAppId ?? '').trim();
    if (requestedAppId.isEmpty) {
      throw StateError('Agora App ID is missing.');
    }

    if (_initialized && _initializedAppId == requestedAppId && _engine != null) {
      return;
    }

    if (_initialized || _engine != null) {
      await destroyEngine();
    }

    liveAppId = requestedAppId;
    final engine = createAgoraRtcEngine();
    _engine = engine;
    try {
      await engine.initialize(
        RtcEngineContext(
          appId: requestedAppId,
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        ),
      );
      await engine.enableVideo();
      await engine.enableAudio();
      await engine.setVideoEncoderConfiguration(
        const VideoEncoderConfiguration(
          dimensions: VideoDimensions(width: 640, height: 360),
          frameRate: 15,
          bitrate: 0,
          orientationMode: OrientationMode.orientationModeAdaptive,
        ),
      );
      _initializedAppId = requestedAppId;
      _initialized = true;
      printLog('[Agora] Engine initialized');
    } catch (_) {
      try {
        await engine.release();
      } catch (_) {}
      _engine = null;
      _initializedAppId = null;
      _initialized = false;
      rethrow;
    }
  }

  Future<void> destroyEngine() async {
    if (!_initialized) return;
    await _engine?.leaveChannel();
    await _engine?.release();
    _engine = null;
    _initializedAppId = null;
    _initialized = false;
    printLog('[Agora] Engine destroyed');
  }

  Future<void> loginRoom({
    required String roomID,
    required String userID,
    required String userName,
    required bool isHost,
    String? token,
    int? uid,
  }) async {
    final engine = _engine;
    if (engine == null || !_initialized) {
      throw StateError('Agora engine is not initialized.');
    }

    final role = isHost
        ? ClientRoleType.clientRoleBroadcaster
        : ClientRoleType.clientRoleAudience;

    try {
      await engine.setClientRole(role: role);
      if (isHost) {
        await engine.enableLocalVideo(true);
        await engine.enableLocalAudio(true);
        await engine.startPreview();
      }
      await engine.joinChannel(
        token: token ?? '',
        channelId: roomID,
        uid: uid ?? 0,
        options: ChannelMediaOptions(
          autoSubscribeAudio: true,
          autoSubscribeVideo: true,
          publishCameraTrack: isHost,
          publishMicrophoneTrack: isHost,
          clientRoleType: role,
        ),
      );
      printLog(
        '[Agora] Joining room=$roomID as ${isHost ? "host" : "audience"}',
      );
    } catch (e) {
      printLog('[Agora] loginRoom error: $e');
      rethrow;
    }
  }

  Future<void> leaveChannel() async {
    try {
      await _engine?.leaveChannel();
      printLog('[Agora] Left channel');
    } catch (e) {
      printLog('[Agora] leaveChannel error: $e');
    }
  }

  Future<void> renewToken(String token) async {
    if (_engine == null || token.trim().isEmpty) return;
    try {
      await _engine!.renewToken(token);
      printLog('[Agora] Token renewed');
    } catch (e) {
      printLog('[Agora] renewToken error: $e');
    }
  }

  Future<void> logoutRoom(String roomID) async {
    try {
      await _engine?.leaveChannel();
      printLog('[Agora] Left room=$roomID');
    } catch (e) {
      printLog('[Agora] logoutRoom error: $e');
    }
  }

  Future<void> startPreview() async {
    if (_engine == null) return;
    await _engine!.startPreview();
    printLog('[Agora] Preview started');
  }

  Future<void> switchRole(bool becomeHost) async {
    try {
      final role = becomeHost
          ? ClientRoleType.clientRoleBroadcaster
          : ClientRoleType.clientRoleAudience;
      await _engine?.setClientRole(role: role);
      await _engine?.updateChannelMediaOptions(
        ChannelMediaOptions(
          publishCameraTrack: becomeHost,
          publishMicrophoneTrack: becomeHost,
          autoSubscribeAudio: true,
          autoSubscribeVideo: true,
          clientRoleType: role,
        ),
      );
      if (becomeHost) {
        Future.delayed(const Duration(milliseconds: 500), () {
          startPreview();
        });
      }
    } catch (e) {
      printLog('[Agora] switchRole error: $e');
    }
  }
}

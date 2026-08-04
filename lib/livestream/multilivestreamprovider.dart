import 'dart:async';
import 'dart:developer';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/utils.dart';
import '/livestream/agora_service.dart';
import '/livestream/fetchgiftmodel.dart' as fetchgift;
import '/model/profilemodel.dart';
import '/webservice/apiservice.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

const int kMultiMaxParticipants = 20;

class InviteInfo {
  final String hostID;
  final String hostName;
  InviteInfo({required this.hostID, required this.hostName});
}

class MultiLiveStreamProvider extends ChangeNotifier {
  // Identity
  bool isHost = false;
  String roomID = '';
  String userID = '';
  String userName = '';
  String userImage = '';

  int localAgoraUID = 0;
  int globalHeartCount = 0;
  int _peakViewerCount = 0;

  final Map<int, String> _agoraUidToAppId = {};
  final Map<String, int> _appIdToAgoraUid = {};
  final Map<int, String> _agoraUidToTempKey = {};
  Map<String, int> followersCount = {};

  final Map<String, bool> _profileFetched = {};

  DateTime? _lastCommentTimestamp;
  StreamSubscription<firestore.DocumentSnapshot>? _roomDocSubscription;

  String get layoutMode {
    final count = participantCount;
    if (count <= 1) return 'solo';
    if (count == 2) return 'duo';
    if (count == 3) return 'trio';
    if (count == 4) return 'quad';
    return 'grid';
  }

  final firestore.FirebaseFirestore _firestore =
      firestore.FirebaseFirestore.instance;

  Widget? localView;
  final Map<int, Widget> _remoteViews = {};

  List<String> activeParticipantIDs = [];
  Map<String, Map<String, String>> roomUsers = {};

  Set<String> joinRequests = {};
  Set<String> pendingInvites = {};
  bool requestSent = false;
  InviteInfo? pendingHostInvite;
  bool isParticipant = false;

  bool isMicOn = true;
  bool isCameraOn = true;
  bool isFrontCamera = false;

  List<ChatModel> commentList = [];
  ScrollController scrollController = ScrollController();

  fetchgift.FetchGiftModel fetchGiftModel = fetchgift.FetchGiftModel();
  List<fetchgift.Result> giftList = [];
  bool giftloadMore = false, giftloading = false;
  int? totalRows, totalPage, currentPage;
  bool? isMorePage;
  String? giftShow;
  Timer? _giftTimer;

  Timer? viewTimer;
  DateTime? liveStartTime;
  String elapsedTime = '00:00';

  ProfileModel profileModel = ProfileModel();

  Map<String, int> giftCounts = {};
  Map<String, int> totalCoinsReceived = {};

  int get totalGiftsReceived => giftCounts[userID] ?? 0;
  int get peakViewerCount => _peakViewerCount;
  int get totalCoinsForUser => totalCoinsReceived[userID] ?? 0;

  bool liveEnded = false;
  bool _loginDone = false;
  bool isInitializing = false;
  String? initializationError;
  Completer<void>? _joinCompleter;
  bool _startedAsHost = false;
  bool _exiting = false;
  bool _callbacksAttached = false;
  RtcEngineEventHandler? _agoraEventHandler;
  bool _renewingAgoraToken = false;
  bool _isReconnecting = false;
  Timer? _reconnectTimeoutTimer;
  static const Duration _reconnectTimeout = Duration(seconds: 75);

  StreamSubscription? _broadcastSub;
  StreamSubscription? _signalSub;

  Map<String, int> get appIdToAgoraUid => Map.unmodifiable(_appIdToAgoraUid);

  // Getters
  int get participantCount => activeParticipantIDs.length;
  bool get canAcceptMore => activeParticipantIDs.length < kMultiMaxParticipants;
  Timer? _hostAliveTimer;
  Timer? _heartbeatTimer;
  Timer? _sessionSyncTimer;
  bool _sessionSyncInFlight = false;

  bool _hostSeemsAlive = true;
  DateTime? _lastHeartbeatSeen;

  void _startHeartbeat() {
    if (!isHost) return;
    _heartbeatTimer?.cancel();
    Future<void> sendHeartbeat() async {
      try {
        await Future.wait([
          _firestore.collection('live_rooms').doc(roomID).update({
            'lastHeartbeat': FieldValue.serverTimestamp(),
          }),
          ApiService().sendLiveHeartbeat(roomID),
        ]);
      } catch (e) {
        debugPrint('[ML] live heartbeat failed: $e');
      }
    }

    sendHeartbeat();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      sendHeartbeat();
    });
  }

  void _startSessionReconciliation() {
    if (!isHost) return;
    _sessionSyncTimer?.cancel();

    Future<void> sync() async {
      if (_sessionSyncInFlight || liveEnded || _exiting || roomID.isEmpty) return;
      _sessionSyncInFlight = true;
      try {
        final response = await ApiService().getLiveSessionStatus(roomID);
        final result = response['result'];
        if (result is! Map) return;
        final shouldExit = result['should_exit'] == true;
        final status = result['session_status']?.toString() ?? 'unknown';
        if (shouldExit) {
          debugPrint('[ML] server ended session; status=$status room=$roomID');
          await _handleLiveEnded();
        }
      } catch (e) {
        // A temporary API/network failure must not terminate a healthy Agora room.
        debugPrint('[ML] session reconciliation failed: $e');
      } finally {
        _sessionSyncInFlight = false;
      }
    }

    sync();
    _sessionSyncTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      sync();
    });
  }

  void _handleHostDisappeared() {
    if (liveEnded) return;
    if (isParticipant) {
      leaveStage();
    } else {
      leaveRoom();
    }
  }

  int get viewerCount {
    final pts = activeParticipantIDs.toSet();
    return roomUsers.keys
        .where((id) => !pts.contains(id) && id != userID)
        .length;
  }

  Future<void> incrementHeartCount() async {
    globalHeartCount++;
    safeNotify();
    await _sendBroadcast({'type': 'heart_update', 'count': globalHeartCount});
  }

  Future<void> _ensureProfileFetched(String userId) async {
    if (userId == userID) return;
    if (_profileFetched[userId] == true) return;
    _profileFetched[userId] = true;
    try {
      final profile = await ApiService().profile(userId);
      if (profile.status == 200 &&
          profile.result != null &&
          profile.result!.isNotEmpty) {
        final user = profile.result!.first;
        followersCount[userId] = 0;

        if (user.isFollow == 1) {
          followingIds.add(userId);
        } else {
          followingIds.remove(userId);
        }

        final existing = roomUsers[userId];
        if (existing != null) {
          roomUsers[userId] = {
            'name': user.fullName ?? existing['name'] ?? 'User',
            'image': user.image ?? existing['image'] ?? 'image',
          };
        } else {
          roomUsers[userId] = {
            'name': user.fullName ?? userId,
            'image': user.image ?? '',
          };
        }
        safeNotify();
      }
    } catch (e) {
      debugPrint('[ML] Failed to fetch profile for $userId: $e');
    }
  }

  Widget? remoteViewForUser(String appId) {
    final agoraUid = _appIdToAgoraUid[appId];
    if (agoraUid != null) return _remoteViews[agoraUid];
    return null;
  }

  Map<int, Widget> get allRemoteViews => Map.unmodifiable(_remoteViews);
  String? appIdForAgoraUid(int agoraUid) => _agoraUidToAppId[agoraUid];
  Widget? remoteViewForAgoraUid(int agoraUid) => _remoteViews[agoraUid];
  final Set<String> followingIds = {};

  bool isFollowing(String targetId) => followingIds.contains(targetId);

  Future<void> toggleFollow(
    String targetId,
    String name,
    BuildContext context,
  ) async {
    if (targetId == userID) return;
    final wasFollowing = followingIds.contains(targetId);
    if (wasFollowing) {
      followingIds.remove(targetId);
      followersCount[targetId] = (followersCount[targetId] ?? 0) - 1;
    } else {
      followingIds.add(targetId);
      followersCount[targetId] = (followersCount[targetId] ?? 0) + 1;
    }
    safeNotify();

    // Broadcast to all participants
    await _sendBroadcast({
      'type': 'follow_update',
      'userId': targetId,
      'followersCount': followersCount[targetId],
      'isFollowing': !wasFollowing,
    });

    // Also send a direct signal to the target user for instant update
    await _sendSignal(targetId, {
      'type': 'follow_update_direct',
      'targetUserId': targetId,
      'followersCount': followersCount[targetId],
    });

    try {
      await ApiService().followUnfollow(targetId);
      if (context.mounted) {
        Utils.displaySuccessMotionToast(
          context,
          "success",
          wasFollowing ? 'Unfollowed $name' : 'Followed $name',
          false,
        );
      }
    } catch (e) {
      // Rollback on error
      if (wasFollowing) {
        followingIds.add(targetId);
        followersCount[targetId] = (followersCount[targetId] ?? 0) + 1;
      } else {
        followingIds.remove(targetId);
        followersCount[targetId] = (followersCount[targetId] ?? 0) - 1;
      }
      debugPrint('[ML] toggleFollow error: $e');
      safeNotify();
    }
  }

  void safeNotify() {
    Future.microtask(() {
      if (hasListeners) notifyListeners();
    });
  }

  // Firestore helpers
  firestore.CollectionReference get _broadcastCol =>
      _firestore.collection('live_rooms').doc(roomID).collection('broadcasts');
  firestore.CollectionReference get _signalCol =>
      _firestore.collection('live_rooms').doc(roomID).collection('signals');

  Future<void> _sendBroadcast(Map<String, dynamic> data) async {
    try {
      await _broadcastCol.add({
        ...data,
        'ts': firestore.FieldValue.serverTimestamp(),
        'from': userID,
      });
    } catch (e) {
      debugPrint('[ML] _sendBroadcast error: $e');
    }
  }

  Future<void> _sendSignal(String toUserID, Map<String, dynamic> data) async {
    try {
      await _signalCol.add({
        ...data,
        'to': toUserID,
        'from': userID,
        'ts': firestore.FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[ML] _sendSignal error: $e');
    }
  }

  void _listenBroadcasts() {
    _broadcastSub?.cancel();
    final startTime = _lastCommentTimestamp ?? DateTime.now();
    _broadcastSub = _broadcastCol
        .orderBy('ts')
        .where('ts', isGreaterThan: firestore.Timestamp.fromDate(startTime))
        .snapshots()
        .listen((snap) {
          for (final change in snap.docChanges) {
            if (change.type != firestore.DocumentChangeType.added) continue;
            final data = change.doc.data() as Map<String, dynamic>?;
            if (data == null) continue;
            try {
              _handleBroadcast(data);
            } catch (e, st) {
              debugPrint('[ML] _handleBroadcast failed for data=${data.toString()}: $e\n$st');
            }
          }
        });
  }

  void _listenSignals() {
    _signalSub?.cancel();
    final now = DateTime.now().millisecondsSinceEpoch;
    _signalSub = _signalCol
        .where('to', isEqualTo: userID)
        .where(
          'ts',
          isGreaterThan: firestore.Timestamp.fromMillisecondsSinceEpoch(now),
        )
        .orderBy('ts')
        .snapshots()
        .listen((snap) {
          for (final change in snap.docChanges) {
            if (change.type != firestore.DocumentChangeType.added) continue;
            final data = change.doc.data() as Map<String, dynamic>?;
            if (data == null) continue;
            _handleSignal(data);
          }
        });
  }

  void _handleBroadcast(Map<String, dynamic> data) {
    final type = data['type'] as String?;
    final from = data['from'] as String?;

    if (type == 'heart_update') {
      final newCount = (data['count'] as num?)?.toInt() ?? 0;
      if (newCount > globalHeartCount) {
        globalHeartCount = newCount;
        safeNotify();
      }
    }

    if (type == 'follow_update') {
      final targetId = data['targetId'] as String?;
      final isFollowing = data['isFollowing'] as bool?;
      if (targetId != null && isFollowing != null) {
        final delta = isFollowing ? 1 : -1;
        final current = followersCount[targetId] ?? 0;
        followersCount[targetId] = current + delta;
        safeNotify();
      }
    }

    if (type == 'profile_update') {
      final uid = data['userId'] as String?;
      if (uid == null || uid == userID) return;
      final name = (data['userName'] as String?)?.isNotEmpty == true
          ? data['userName'] as String
          : uid;
      final image = data['image'] as String? ?? '';
      final agoraUid = (data['agoraUid'] as num?)?.toInt();

      roomUsers[uid] = {'name': name, 'image': image};
      if (agoraUid != null) {
        _agoraUidToAppId[agoraUid] = uid;
        _appIdToAgoraUid[uid] = agoraUid;
        final tempKey = _agoraUidToTempKey.remove(agoraUid);
        if (tempKey != null) roomUsers.remove(tempKey);
      }
      _onRoomUsersChanged();
      _ensureProfileFetched(uid);
      return;
    }

    if (type == 'chat') {
      if (from != null && from != userID) {
        _addComment(
          ChatModel(
            userId: from,
            comment: data['comment'] as String?,
            fullName: data['full_name'] as String?,
            userName: data['user_name'] as String?,
            image: data['image'] as String?,
          ),
        );
      }
    }

    if (type == 'gift') {
      final target = data['target'] as String?;
      final coins = (data['coins'] as num?)?.toInt() ?? 0;
      final url = data['url'] as String? ?? '';
      if (target != null && coins > 0) {
        totalCoinsReceived[target] = (totalCoinsReceived[target] ?? 0) + coins;
        safeNotify();
        if (isHost) {
          _sendBroadcast({
            'type': 'coin_totals_broadcast',
            'totals': totalCoinsReceived.map(
              (k, v) => MapEntry(k, v.toString()),
            ),
          });
        }
      }
      if (target == userID && from != userID && url.isNotEmpty) {
        _showGiftOverlay(url, incrementCounter: false);
      }
    }

    if (type == 'coin_totals_broadcast') {
      final totalsRaw = data['totals'];
      if (totalsRaw is Map) {
        final totalsData = Map<String, dynamic>.from(totalsRaw);
        for (final entry in totalsData.entries) {
          final coins = int.tryParse(entry.value.toString()) ?? 0;
          if (coins > (totalCoinsReceived[entry.key] ?? 0)) {
            totalCoinsReceived[entry.key] = coins;
          }
        }
        safeNotify();
      } else if (totalsRaw is List) {
        for (final item in totalsRaw) {
          if (item is Map && item.containsKey('key')) {
            final key = item['key'].toString();
            final coins = int.tryParse(item['value']?.toString() ?? '') ?? 0;
            if (coins > (totalCoinsReceived[key] ?? 0)) totalCoinsReceived[key] = coins;
          }
        }
        safeNotify();
      } else {
        debugPrint('[ML] coin_totals_broadcast: unexpected totals type=${totalsRaw.runtimeType}');
      }
    }

    if (type == 'multi_state') {
      activeParticipantIDs = _parseStringList(data['participants']);
      safeNotify();
    }

    if (type == 'multi_join_request' && isHost) {
      final requestFrom = data['from'] as String?;
      if (requestFrom != null && requestFrom != userID) {
        joinRequests.add(requestFrom);
        final name = data['name'] as String?;
        if (name != null && name.isNotEmpty) {
          roomUsers[requestFrom] ??= {'name': name, 'image': ''};
          roomUsers[requestFrom]!['name'] = name;
        }
        _onRoomUsersChanged();
      }
    }

    if (type == 'request_participants_broadcast' && isHost) {
      _sendBroadcast({
        'type': 'participant_list_broadcast',
        'list': activeParticipantIDs,
      });
    }

    if (type == 'participant_list_broadcast' && !isHost) {
      activeParticipantIDs = _parseStringList(data['list']);
      safeNotify();
    }
  }

  void _handleSignal(Map<String, dynamic> data) async {
    final type = data['type'] as String?;
    final from = data['from'] as String?;
    if (from == null) return;

    if (type == 'follow_update_direct') {
      final targetId = data['targetUserId'] as String?;
      final newCount = (data['followersCount'] as num?)?.toInt() ?? 0;
      if (targetId == userID) {
        followersCount[targetId!] = newCount;
        safeNotify();
      }
    }

    if (type == 'multi_invite' && !isHost && !isParticipant) {
      pendingHostInvite = InviteInfo(
        hostID: from,
        hostName: roomUsers[from]?['name'] ?? from,
      );
      safeNotify();
    } else if (type == 'multi_accept' && isHost) {
      pendingInvites.remove(from);
      joinRequests.remove(from);
      await _addParticipant(from, roomUsers[from]?['name'] ?? from);
    } else if (type == 'multi_decline' && isHost) {
      pendingInvites.remove(from);
      joinRequests.remove(from);
      safeNotify();
    } else if (type == 'multi_invite_accept' && !isHost) {
      pendingHostInvite = null;
      requestSent = false;
      await _activateAsParticipant();
    } else if (type == 'multi_kick' && !isHost) {
      await deactivateAsParticipant();
    } else if (type == 'multi_leave_notify' && isHost) {
      await _removeParticipantByID(from, broadcastState: true);
    } else if (type == 'request_participants_direct' && isHost) {
      await _sendSignal(from, {
        'type': 'participant_list_direct',
        'list': activeParticipantIDs,
      });
    } else if (type == 'participant_list_direct' && !isHost) {
      activeParticipantIDs = (data['list'] as List?)?.cast<String>() ?? [];
      safeNotify();
    }
  }

  // Firestore room helpers
  Future<void> _saveRoomToFirestore() async {
    if (!isHost) return;
    try {
      await _firestore.collection('live_rooms').doc(roomID).set({
        'roomId': roomID,
        'hostId': userID,
        'hostName': userName,
        'hostImage': userImage,
        'startedAt': firestore.FieldValue.serverTimestamp(),
        'status': 'live',
        'viewerCount': 0,
      });
    } catch (e) {
      debugPrint('[ML] _saveRoomToFirestore error: $e');
    }
  }

  Future<T> _retryEndStep<T>(
    Future<T> Function() action, {
    int attempts = 3,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    Object? lastError;
    for (var attempt = 1; attempt <= attempts; attempt++) {
      try {
        return await action().timeout(timeout);
      } catch (e) {
        lastError = e;
        debugPrint('[ML] end step attempt $attempt/$attempts failed: $e');
        if (attempt < attempts) {
          await Future.delayed(Duration(milliseconds: 400 * attempt));
        }
      }
    }
    throw lastError ?? StateError('Live end step failed');
  }

  Future<void> _deleteRoomFromFirestore() async {
    if (!isHost) return;
    await _retryEndStep<void>(
      () => _firestore.collection('live_rooms').doc(roomID).delete(),
    );
  }

  void _onRoomUsersChanged() {
    if (isHost && viewerCount > _peakViewerCount) {
      _peakViewerCount = viewerCount;
    }
    safeNotify();
    if (isHost) {
      _updateViewerCountInFirestore();
    }
  }

  Future<void> _updateViewerCountInFirestore() async {
    if (!isHost) return;
    final docRef = _firestore.collection('live_rooms').doc(roomID);
    try {
      await docRef.update({'viewerCount': viewerCount});
    } catch (e) {
      try {
        await docRef.set({
          'roomId': roomID,
          'hostId': userID,
          'hostName': userName,
          'hostImage': userImage,
          'startedAt': firestore.FieldValue.serverTimestamp(),
          'status': 'live',
          'viewerCount': viewerCount,
        }, firestore.SetOptions(merge: true));
      } catch (e2) {
        debugPrint('[ML] _updateViewerCountInFirestore error: $e2');
      }
    }
  }

  void _listenToRoomDocument() {
    _roomDocSubscription?.cancel();
    _roomDocSubscription = _firestore
        .collection('live_rooms')
        .doc(roomID)
        .snapshots()
        .listen((snapshot) {
          if (!snapshot.exists) {
            _handleHostDisappeared();
            return;
          }
          final data = snapshot.data()!;

          final startMs = data['liveStartTime'] as int?;
          if (startMs != null && liveStartTime == null) {
            liveStartTime = DateTime.fromMillisecondsSinceEpoch(startMs);
            _startOrUpdateTimer();
            safeNotify();
          }

          if (!isHost) {
            final heartbeat = data['lastHeartbeat'] as Timestamp?;
            _lastHeartbeatSeen = heartbeat?.toDate();
            if (heartbeat == null) {
              _startHostAliveTimeout();
            } else {
              final diff = DateTime.now().difference(_lastHeartbeatSeen!);
              if (diff.inSeconds > 30) {
                _handleHostDisappeared();
              } else {
                _hostAliveTimer?.cancel();
              }
            }
          }
        });
  }

  void _startHostAliveTimeout() {
    _hostAliveTimer?.cancel();
    _hostAliveTimer = Timer(const Duration(seconds: 35), () {
      if (!_hostSeemsAlive) return;
      _handleHostDisappeared();
    });
  }

  // Init
  Future<void> init() async {
    debugPrint('[ML] init() user=$userID room=$roomID isHost=$isHost');

    totalCoinsReceived.clear();
    giftCounts.clear();
    commentList.clear();
    giftList.clear();
    activeParticipantIDs.clear();
    joinRequests.clear();
    pendingInvites.clear();
    roomUsers.clear();
    followingIds.clear();
    _remoteViews.clear();
    _agoraUidToAppId.clear();
    _appIdToAgoraUid.clear();
    _agoraUidToTempKey.clear();
    elapsedTime = '00:00';
    _peakViewerCount = 0;
    liveStartTime = null;
    giftShow = null;
    liveEnded = false;
    _loginDone = false;
    isInitializing = true;
    initializationError = null;
    _joinCompleter = Completer<void>();
    _startedAsHost = false;
    isParticipant = false;
    requestSent = false;
    pendingHostInvite = null;

    if (isHost) {
      final cameraStatus = await Permission.camera.request();
      final microphoneStatus = await Permission.microphone.request();
      if (!cameraStatus.isGranted || !microphoneStatus.isGranted) {
        isInitializing = false;
        final permanentlyDenied =
            cameraStatus.isPermanentlyDenied || microphoneStatus.isPermanentlyDenied;
        initializationError = permanentlyDenied
            ? 'Camera or microphone permission is blocked. Open phone Settings, allow both permissions, then try again.'
            : 'Camera and microphone permissions are required to start live.';
        safeNotify();
        throw StateError(initializationError!);
      }
    }

    try {
      _detachCallbacks();
      await _loginRoom();
      await _joinCompleter!.future.timeout(
        const Duration(seconds: 35),
        onTimeout: () => throw TimeoutException(
          'Live connection took too long. Check your internet and try again.',
        ),
      );

      await _loadRecentComments();
      _listenToRoomDocument();

      // Fetch existing profile updates to populate names/images.
      await _loadExistingProfileUpdates();
      isInitializing = false;
      initializationError = null;
      safeNotify();
    } catch (e) {
      isInitializing = false;
      initializationError = e.toString().replaceFirst('Bad state: ', '');
      safeNotify();
      try {
        await AgoraService.instance.leaveChannel();
      } catch (_) {}
      rethrow;
    }

    // if (!isHost) {
    //   Future.microtask(() => _fetchHostIdAndRequestParticipantList());
    // }
  }

  Future<void> _loadExistingProfileUpdates() async {
    try {
      final query = _broadcastCol
          .where('type', isEqualTo: 'profile_update')
          .orderBy('ts', descending: false)
          .limit(50);
      final snapshot = await query.get();
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        _handleBroadcast(data);
      }
    } catch (e) {
      debugPrint('[ML] _loadExistingProfileUpdates error: $e');
    }
  }

  @override
  void dispose() {
    viewTimer?.cancel();
    _giftTimer?.cancel();
    scrollController.dispose();
    _broadcastSub?.cancel();
    _signalSub?.cancel();
    _roomDocSubscription?.cancel();
    _detachCallbacks();
    _profileFetched.clear();
    followersCount.clear();
    _heartbeatTimer?.cancel();
    _sessionSyncTimer?.cancel();
    _hostAliveTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadRecentComments() async {
    try {
      final query = _broadcastCol
          .where('type', isEqualTo: 'chat')
          .orderBy('ts', descending: true)
          .limit(50);
      final snapshot = await query.get();
      if (snapshot.docs.isEmpty) return;

      final docs = snapshot.docs.reversed.toList();
      DateTime? latestTs;
      for (final doc in docs) {
        final data = doc.data() as Map<String, dynamic>;
        final ts = (data['ts'] as firestore.Timestamp?)?.toDate();
        if (ts != null && (latestTs == null || ts.isAfter(latestTs))) {
          latestTs = ts;
        }
        _addComment(
          ChatModel(
            userId: data['from'] as String?,
            comment: data['comment'] as String?,
            fullName: data['full_name'] as String?,
            userName: data['user_name'] as String?,
            image: data['image'] as String?,
          ),
        );
      }
      if (latestTs != null) _lastCommentTimestamp = latestTs;
    } catch (e) {
      debugPrint('[ML] _loadRecentComments error: $e');
    }
  }

  Future<void> _loginRoom() async {
    try {
      debugPrint('[ML] loginRoom room=$roomID user=$userID isHost=$isHost');
      final tokenResponse = await ApiService().generateAgoraToken(
        channelName: roomID,
        userId: int.tryParse(userID),
        role: isHost ? 1 : 2,
      );
      final tokenResult = tokenResponse.result;
      if (tokenResponse.status != 200 ||
          tokenResult == null ||
          tokenResult.token.trim().isEmpty ||
          tokenResult.appId.trim().isEmpty ||
          tokenResult.uid <= 0) {
        throw StateError(
          tokenResponse.message.isNotEmpty
              ? tokenResponse.message
              : 'Unable to obtain a valid Agora token.',
        );
      }

      await AgoraService.instance.initEngine(appId: tokenResult.appId);
      _attachCallbacks();
      await AgoraService.instance.loginRoom(
        roomID: roomID,
        userID: userID,
        userName: userName,
        isHost: isHost,
        token: tokenResult.token,
        uid: tokenResult.uid,
      );
      _setHighVolume();

      roomUsers[userID] = {'name': userName, 'image': userImage};
      if (isHost) {
        activeParticipantIDs = [userID];
      }

      _listenBroadcasts();
      _listenSignals();

      if (!isHost) {
        Future.microtask(_fetchHostIdAndRequestParticipantList);
      }

      safeNotify();
    } catch (e) {
      debugPrint('[ML] loginRoom error: $e');
      rethrow;
    }
  }

  // Agora callbacks
  void _attachCallbacks() {
    if (_callbacksAttached) return;
    _callbacksAttached = true;

    _agoraEventHandler = RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) async {
          debugPrint('[ML] onJoinChannelSuccess uid=${connection.localUid}');
          localAgoraUID = connection.localUid ?? 0;
          _agoraUidToAppId[localAgoraUID] = userID;
          _appIdToAgoraUid[userID] = localAgoraUID;

          // Attach the camera immediately. Backend/Firestore activation must not
          // hold the preview hostage, otherwise the UI remains on Starting live.
          if (isHost || isParticipant) {
            localView = AgoraVideoView(
              controller: VideoViewController(
                rtcEngine: AgoraService.instance.engine,
                canvas: const VideoCanvas(uid: 0),
              ),
            );
            try {
              await AgoraService.instance.startPreview();
            } catch (e) {
              debugPrint('[ML] local preview start failed: $e');
            }
          }

          if (!activeParticipantIDs.contains(userID) && (isHost || isParticipant)) {
            activeParticipantIDs.add(userID);
          }
          _loginDone = true;
          if (_joinCompleter?.isCompleted == false) {
            _joinCompleter!.complete();
          }
          safeNotify();

          // Activate the host session in the background after the camera is visible.
          if (isHost && !_startedAsHost) {
            unawaited(_startAsHost().catchError((Object e, StackTrace st) {
              debugPrint('[ML] host activation failed: $e');
              initializationError = e.toString().replaceFirst('Bad state: ', '');
              safeNotify();
            }));
          }

          await _sendBroadcast({
            'type': 'profile_update',
            'userId': userID,
            'userName': userName,
            'image': userImage,
            'agoraUid': localAgoraUID,
          });
        },

        onUserJoined: (connection, remoteUid, elapsed) {
          debugPrint('[ML] onUserJoined remoteUid=$remoteUid');
          final tempKey = 'temp_$remoteUid';
          _agoraUidToTempKey[remoteUid] = tempKey;
          if (!_agoraUidToAppId.containsKey(remoteUid)) {
            roomUsers[tempKey] = {'name': 'Guest', 'image': ''};
          }
          _remoteViews[remoteUid] = AgoraVideoView(
            controller: VideoViewController.remote(
              rtcEngine: AgoraService.instance.engine,
              canvas: VideoCanvas(uid: remoteUid),
              connection: RtcConnection(channelId: roomID),
            ),
          );
          // Force rebuild after 1 second to ensure view attaches
          Future.delayed(const Duration(seconds: 1), () {
            if (_remoteViews[remoteUid] != null) safeNotify();
          });
          _onRoomUsersChanged();
          final appId = _agoraUidToAppId[remoteUid];
          if (appId != null) {
            _ensureProfileFetched(appId);
          }
        },

        onUserOffline: (connection, remoteUid, reason) {
          log('[ML] onUserOffline remoteUid=$remoteUid reason=$reason');
          _remoteViews.remove(remoteUid);
          final appId = _agoraUidToAppId.remove(remoteUid);
          if (appId != null) {
            _appIdToAgoraUid.remove(appId);
            activeParticipantIDs.remove(appId);
            joinRequests.remove(appId);
            pendingInvites.remove(appId);
            roomUsers.remove(appId);
          }
          final tempKey = _agoraUidToTempKey.remove(remoteUid);
          if (tempKey != null) roomUsers.remove(tempKey);
          _onRoomUsersChanged();
        },

        onLeaveChannel: (connection, stats) {
          debugPrint('[ML] onLeaveChannel');
          _loginDone = false;
        },

        onTokenPrivilegeWillExpire: (connection, token) {
          _renewAgoraToken();
        },

        onRequestToken: (connection) {
          _renewAgoraToken();
        },

        onConnectionStateChanged: (connection, state, reason) {
          _handleAgoraConnectionState(state, reason);
        },

        onError: (err, msg) {
          debugPrint('[ML] Agora error=$err msg=$msg');
          if (!_loginDone && _joinCompleter?.isCompleted == false) {
            final detail = msg.trim().isEmpty ? err.toString() : msg.trim();
            _joinCompleter!.completeError(
              StateError('Unable to connect to live streaming: $detail'),
            );
          }
        },
      );
    AgoraService.instance.engine.registerEventHandler(_agoraEventHandler!);
  }

  void _detachCallbacks() {
    if (!_callbacksAttached) return;
    _callbacksAttached = false;
    final handler = _agoraEventHandler;
    _agoraEventHandler = null;
    if (handler == null) return;
    try {
      AgoraService.instance.engine.unregisterEventHandler(handler);
    } catch (_) {}
  }

  void _handleAgoraConnectionState(
    ConnectionStateType state,
    ConnectionChangedReasonType reason,
  ) {
    if (_exiting || liveEnded) return;

    final stateName = state.toString().toLowerCase();
    debugPrint('[ML] Agora connection state=$state reason=$reason');

    if (stateName.contains('reconnecting') ||
        stateName.contains('disconnected')) {
      _beginReconnectRecovery();
      return;
    }

    if (stateName.contains('connected')) {
      _completeReconnectRecovery();
      return;
    }

    if (stateName.contains('failed')) {
      _beginReconnectRecovery(forceTimeout: true);
    }
  }

  void _beginReconnectRecovery({bool forceTimeout = false}) {
    if (_exiting || liveEnded) return;
    if (!_isReconnecting) {
      _isReconnecting = true;
      if (isHost) {
        ApiService().updateLiveConnection(roomID, 'reconnecting').catchError(
          (e) => debugPrint('[ML] unable to mark reconnecting: $e'),
        );
      }
    }

    _renewAgoraToken(publisher: isHost || isParticipant);
    _reconnectTimeoutTimer?.cancel();
    _reconnectTimeoutTimer = Timer(
      forceTimeout ? const Duration(seconds: 30) : _reconnectTimeout,
      _handleReconnectTimeout,
    );
    safeNotify();
  }

  Future<void> _completeReconnectRecovery() async {
    if (!_isReconnecting || _exiting || liveEnded) return;
    _reconnectTimeoutTimer?.cancel();
    _reconnectTimeoutTimer = null;

    try {
      final shouldPublish = isHost || isParticipant;
      await _renewAgoraToken(publisher: shouldPublish);
      await AgoraService.instance.switchRole(shouldPublish);
      if (shouldPublish && isCameraOn) {
        await AgoraService.instance.startPreview();
      }
      if (isHost) {
        await ApiService().updateLiveConnection(roomID, 'live');
      }
      _isReconnecting = false;
      safeNotify();
    } catch (e) {
      debugPrint('[ML] reconnect role restoration failed: $e');
      _beginReconnectRecovery();
    }
  }

  Future<void> _handleReconnectTimeout() async {
    if (!_isReconnecting || _exiting || liveEnded) return;
    debugPrint('[ML] Agora reconnect timeout room=$roomID');

    if (isHost) {
      try {
        await ApiService().updateLiveConnection(roomID, 'failed');
      } catch (e) {
        debugPrint('[ML] unable to mark reconnect failure: $e');
      }
      try {
        await _deleteRoomFromFirestore();
      } catch (_) {}
    }

    _isReconnecting = false;
    liveEnded = true;
    try {
      await AgoraService.instance.leaveChannel();
    } catch (_) {}
    safeNotify();
  }

  Future<void> _renewAgoraToken({bool publisher = false}) async {
    if (_renewingAgoraToken) return;
    _renewingAgoraToken = true;
    try {
      final shouldPublish = publisher || isHost || isParticipant;
      final response = await ApiService().generateAgoraToken(
        channelName: roomID,
        userId: int.tryParse(userID),
        role: shouldPublish ? 1 : 2,
      );
      final result = response.result;
      if (response.status != 200 || result == null || result.token.isEmpty) {
        throw StateError(response.message);
      }
      await AgoraService.instance.renewToken(result.token);
    } catch (e) {
      debugPrint('[ML] Agora token renewal failed: $e');
    } finally {
      _renewingAgoraToken = false;
    }
  }

  Future<void> _startAsHost() async {
    if (_startedAsHost) return;
    _startedAsHost = true;
    try {
      final ms = DateTime.now().millisecondsSinceEpoch;
      liveStartTime = DateTime.fromMillisecondsSinceEpoch(ms);
      _startOrUpdateTimer();
      _setHighVolume();

      // Firestore must exist before Laravel exposes the room as live.
      await _saveRoomToFirestore();
      await _firestore.collection('live_rooms').doc(roomID).update({
        'liveStartTime': ms,
      });
      await _persistParticipantState();

      final activated = await ApiService().activateLive(roomID);
      if (activated.status != 200) {
        throw StateError(activated.message ?? 'Unable to activate live session.');
      }

      _startHeartbeat();
      _startSessionReconciliation();
      safeNotify();
    } catch (e) {
      _startedAsHost = false;
      viewTimer?.cancel();
      liveStartTime = null;
      try {
        await _deleteRoomFromFirestore();
      } catch (_) {}
      try {
        await ApiService().failLiveStart(roomID);
      } catch (_) {}
      try {
        await AgoraService.instance.logoutRoom(roomID);
      } catch (_) {}
      log("Start as host error: $e");
      rethrow;
    }
  }

  void _startOrUpdateTimer() {
    viewTimer?.cancel();
    if (liveStartTime == null) return;
    viewTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final diff = DateTime.now().difference(liveStartTime!);
      final mm = diff.inMinutes.remainder(60).toString().padLeft(2, '0');
      final ss = diff.inSeconds.remainder(60).toString().padLeft(2, '0');
      elapsedTime = '$mm:$ss';
      safeNotify();
    });
  }

  // Participant management
  Future<void> _addParticipant(String guestId, String guestName) async {
    if (activeParticipantIDs.contains(guestId) || !canAcceptMore) return;
    activeParticipantIDs.add(guestId);
    roomUsers[guestId] ??= {'name': guestName, 'image': ''};
    await _persistParticipantState();
    _onRoomUsersChanged();
  }

  Future<void> _removeParticipantByID(
    String uid, {
    bool broadcastState = false,
  }) async {
    activeParticipantIDs.remove(uid);
    if (broadcastState) await _persistParticipantState();
    _onRoomUsersChanged();
  }

  Future<void> _persistParticipantState() async {
    try {
      await _firestore.collection('live_rooms').doc(roomID).update({
        'participants': activeParticipantIDs,
      });
      await _sendBroadcast({
        'type': 'multi_state',
        'participants': activeParticipantIDs,
      });
    } catch (e) {
      debugPrint('[ML] _persistParticipantState error: $e');
    }
  }

  List<String> _parseStringList(dynamic raw) {
    if (raw is List) return raw.whereType<String>().toList();
    if (raw is Iterable) return raw.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList();
    if (raw is Map) return raw.keys.map((k) => k.toString()).toList();
    return <String>[];
  }

  // Activate / deactivate as participant
  Future<void> _activateAsParticipant() async {
    if (isParticipant) return;
    isParticipant = true;
    final cameraStatus = await Permission.camera.request();
    final microphoneStatus = await Permission.microphone.request();
    if (!cameraStatus.isGranted || !microphoneStatus.isGranted) {
      isParticipant = false;
      final permanentlyDenied =
          cameraStatus.isPermanentlyDenied || microphoneStatus.isPermanentlyDenied;
      throw StateError(
        permanentlyDenied
            ? 'Camera or microphone permission is blocked. Open phone Settings, allow both permissions, then try again.'
            : 'Camera and microphone permissions are required to join the live stage.',
      );
    }
    if (!activeParticipantIDs.contains(userID)) {
      activeParticipantIDs.add(userID);
    }
    await _renewAgoraToken(publisher: true);
    await AgoraService.instance.switchRole(true);
    _setHighVolume();
    await _sendBroadcast({
      'type': 'profile_update',
      'userId': userID,
      'userName': userName,
      'image': userImage,
      'agoraUid': localAgoraUID,
    });
    localView = AgoraVideoView(
      controller: VideoViewController(
        rtcEngine: AgoraService.instance.engine,
        canvas: const VideoCanvas(uid: 0),
      ),
    );
    _onRoomUsersChanged();
  }

  Future<void> deactivateAsParticipant() async {
    if (!isParticipant && !isHost) return;
    isParticipant = false;
    requestSent = false;
    activeParticipantIDs.remove(userID);
    await AgoraService.instance.switchRole(false);
    localView = null;
    _onRoomUsersChanged();
  }

  // Chat
  Future<void> sendChatComment(String comment) async {
    if (comment.trim().isEmpty) return;
    _addComment(
      ChatModel(
        userId: userID,
        userName: userName,
        fullName: userName,
        image: userImage,
        comment: comment,
      ),
    );
    await _sendBroadcast({
      'type': 'chat',
      'userId': userID,
      'user_name': userName,
      'full_name': userName,
      'image': userImage,
      'comment': comment,
    });
  }

  void _addComment(ChatModel c) {
    commentList.add(c);
    notifyListeners();
    _onScrollDown();
  }

  // Socket comment handler
  Future<void> sendComment({required dynamic socketData}) async {
    _addComment(
      ChatModel(
        userId: socketData['userId'],
        comment: socketData['comment'],
        fullName: socketData['full_name'],
        userName: socketData['user_name'],
        image: socketData['image'],
      ),
    );
  }

  void _onScrollDown() {
    if (!scrollController.hasClients) return;
    Future.delayed(const Duration(milliseconds: 50), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Join request / invite flow
  Future<void> sendJoinRequest() async {
    if (requestSent || !canAcceptMore) return;
    requestSent = true;
    await _sendBroadcast({
      'type': 'multi_join_request',
      'from': userID,
      'name': userName,
    });
    safeNotify();
  }

  Future<void> inviteParticipant(String targetUID) async {
    if (!isHost || pendingInvites.contains(targetUID) || !canAcceptMore) return;
    final approval = await ApiService().authorizeLivePublisher(
      roomId: roomID,
      guestUserId: targetUID,
    );
    if (approval.status != 200) {
      throw StateError(approval.message ?? 'Unable to approve live guest.');
    }
    pendingInvites.add(targetUID);
    await _sendSignal(targetUID, {
      'type': 'multi_invite',
      'host': userID,
      'userName': userName,
    });
    safeNotify();
  }

  Future<void> acceptJoinRequest(String guestID) async {
    if (!isHost || !canAcceptMore) return;
    final approval = await ApiService().authorizeLivePublisher(
      roomId: roomID,
      guestUserId: guestID,
    );
    if (approval.status != 200) {
      throw StateError(approval.message ?? 'Unable to approve live guest.');
    }
    joinRequests.remove(guestID);
    await _sendSignal(guestID, {'type': 'multi_invite_accept', 'host': userID});
    await _addParticipant(guestID, roomUsers[guestID]?['name'] ?? guestID);
  }

  Future<void> declineJoinRequest(String guestID) async {
    if (!isHost) return;
    joinRequests.remove(guestID);
    pendingInvites.remove(guestID);
    await ApiService().revokeLivePublisher(
      roomId: roomID,
      guestUserId: guestID,
    );
    await _sendSignal(guestID, {'type': 'multi_decline'});
    safeNotify();
  }

  Future<void> acceptHostInvite() async {
    final invite = pendingHostInvite;
    if (invite == null) return;
    pendingHostInvite = null;
    await _sendSignal(invite.hostID, {'type': 'multi_accept', 'from': userID});
    await _activateAsParticipant();
  }

  Future<void> declineHostInvite() async {
    final invite = pendingHostInvite;
    if (invite == null) return;
    pendingHostInvite = null;
    requestSent = false;
    await _sendSignal(invite.hostID, {'type': 'multi_decline', 'from': userID});
    safeNotify();
  }

  Future<void> kickParticipant(String targetUID) async {
    if (!isHost) return;
    await ApiService().revokeLivePublisher(
      roomId: roomID,
      guestUserId: targetUID,
    );
    await _sendSignal(targetUID, {'type': 'multi_kick'});
    await _removeParticipantByID(targetUID, broadcastState: true);
  }

  Future<void> leaveStage() async {
    if (!isParticipant) return;
    if (activeParticipantIDs.isNotEmpty) {
      await _sendSignal(activeParticipantIDs.first, {
        'type': 'multi_leave_notify',
      });
    }
    await deactivateAsParticipant();
  }

  // Controls
  void onSwitchMic() {
    isMicOn = !isMicOn;
    AgoraService.instance.engine.enableLocalAudio(isMicOn);
    safeNotify();
  }

  void onToggleCamera() {
    isCameraOn = !isCameraOn;
    AgoraService.instance.engine.enableLocalVideo(isCameraOn);
    safeNotify();
  }

  void onSwitchCamera() {
    isFrontCamera = !isFrontCamera;
    AgoraService.instance.engine.switchCamera();
    safeNotify();
  }

  // Gift
  void showGiftFor({required String url}) => _showGiftOverlay(url);

  void _showGiftOverlay(
    String url, {
    bool incrementCounter = true,
    String? targetUserId,
    int coins = 0,
  }) {
    giftShow = url;
    if (incrementCounter && targetUserId != null && coins > 0) {
      totalCoinsReceived[targetUserId] =
          (totalCoinsReceived[targetUserId] ?? 0) + coins;
    }
    _giftTimer?.cancel();
    _giftTimer = Timer(const Duration(seconds: 3), () {
      giftShow = null;
      safeNotify();
    });
    safeNotify();
  }

  void _setHighVolume() {
    try {
      AgoraService.instance.engine.adjustRecordingSignalVolume(200);
      AgoraService.instance.engine.adjustPlaybackSignalVolume(200);
    } catch (e) {
      debugPrint('[ML] Failed to set volume: $e');
    }
  }

  Future<void> sendGift({
    required String url,
    required String giftId,
    required String targetUserId,
    required int coins,
  }) async {
    await _sendBroadcast({
      'type': 'gift',
      'url': url,
      'from': userID,
      'name': userName,
      'target': targetUserId,
      'coins': coins,
    });
    ApiService().buyGift(giftId, coins, targetUserId, "3", giftId);
    _showGiftOverlay(
      url,
      incrementCounter: false,
      targetUserId: targetUserId,
      coins: coins,
    );
  }

  Future<void> fetchGift(dynamic pageNo) async {
    if (giftloading) return;
    giftloading = true;
    fetchGiftModel = await ApiService().getGift(pageNo);
    if (fetchGiftModel.status == 200) {
      totalRows = fetchGiftModel.totalRows;
      totalPage = fetchGiftModel.totalPage;
      currentPage = fetchGiftModel.currentPage;
      isMorePage = fetchGiftModel.morePage;
      if (fetchGiftModel.result != null) {
        giftList.addAll(fetchGiftModel.result!);
        final map = <int, fetchgift.Result>{};
        for (final g in giftList) {
          map[g.id ?? 0] = g;
        }
        giftList = map.values.toList();
      }
    }
    giftloading = false;
    giftloadMore = false;
    safeNotify();
  }

  void setLoadMore(bool v) {
    giftloadMore = v;
    notifyListeners();
  }

  // Profile
  Future<void> getProfile(dynamic userId) async {
    profileModel = await ApiService().profile(userId);
    safeNotify();
  }

  Future<List<Map<String, String>>> getGiftTargets() async {
    List<String> ids = List.from(activeParticipantIDs);

    if (ids.isEmpty) {
      // Fetch host info from Firestore as fallback
      try {
        final doc = await _firestore.collection('live_rooms').doc(roomID).get();
        final data = doc.data();
        if (data != null) {
          final hostId = data['hostId'] as String? ?? '';
          final hostName = data['hostName'] as String? ?? 'Host';
          final hostImage = data['hostImage'] as String? ?? '';
          if (hostId.isNotEmpty) {
            roomUsers[hostId] ??= {'name': hostName, 'image': hostImage};
            ids = [hostId];
          }
        }
      } catch (e) {
        debugPrint('[ML] getGiftTargets error: $e');
      }
    }

    return ids.map((id) {
      final name = roomUsers[id]?['name'] ?? (id == userID ? userName : 'User');
      final image = roomUsers[id]?['image'] ?? (id == userID ? userImage : '');
      return {'id': id, 'name': name, 'image': image};
    }).toList();
  }

  Future<void> _fetchHostIdAndRequestParticipantList() async {
    if (isHost) return;
    try {
      final doc = await _firestore.collection('live_rooms').doc(roomID).get();
      if (doc.exists) {
        final data = doc.data();
        final hostId = data?['hostId'] as String?;

        // Pre-populate host info from Firestore so the view renders
        // even before profile_update broadcast arrives
        if (hostId != null && hostId.isNotEmpty) {
          final hostName = data?['hostName'] as String? ?? hostId;
          final hostImage = data?['hostImage'] as String? ?? '';
          roomUsers[hostId] ??= {'name': hostName, 'image': hostImage};

          // Direct signal to host for participant list
          await _sendSignal(hostId, {'type': 'request_participants_direct'});
        }
      }
      // Broadcast fallback — host responds with participant_list_broadcast
      await _sendBroadcast({'type': 'request_participants_broadcast'});
      for (final pid in activeParticipantIDs) {
        if (pid != userID) await _ensureProfileFetched(pid);
      }
    } catch (e) {
      debugPrint('[ML] _fetchHostIdAndRequestParticipantList error: $e');
    }
  }

  // End / Leave
  Future<void> endLiveStreaming() async {
    if (_exiting) return;
    _exiting = true;

    final endingRoomId = roomID;
    final endingPeakViewers = _peakViewerCount;
    final endingGiftTotal = totalGiftsReceived;
    final endingChatTotal = commentList.length;

    try {
      if (isHost) {
        // Stop new joins first. This call is idempotent and safe to retry.
        try {
          await _retryEndStep<void>(
            () => ApiService().beginEndLive(endingRoomId),
          );
        } catch (e) {
          debugPrint('[ML] beginEndLive failed; continuing local cleanup: $e');
        }

        // Notify connected viewers before deleting the realtime room.
        try {
          await _retryEndStep<void>(
            () => _sendBroadcast({'type': 'live_ended'}),
            attempts: 2,
            timeout: const Duration(seconds: 4),
          );
        } catch (e) {
          debugPrint('[ML] live_ended broadcast failed: $e');
        }

        try {
          await _deleteRoomFromFirestore();
        } catch (e) {
          debugPrint('[ML] Firestore live-room deletion failed: $e');
        }
      }

      // Leave Agora before final server closure so media publishing is stopped.
      await AgoraService.instance.logoutRoom(endingRoomId);

      if (isHost) {
        try {
          await _retryEndStep<void>(
            () => ApiService().endLive(
              endingRoomId,
              totalView: endingPeakViewers,
              totalGift: endingGiftTotal,
              totalLiveChat: endingChatTotal,
            ),
          );
        } catch (e) {
          // The server remains in `ending`; Patch 2E stale cleanup can finish it.
          debugPrint('[ML] final endLive sync failed after retries: $e');
        }
      }

      await _handleLiveEnded(leaveAgora: false);
    } finally {
      _exiting = false;
    }
  }

  Future<void> leaveRoom() async {
    if (_exiting) return;
    _exiting = true;
    viewTimer?.cancel();
    _broadcastSub?.cancel();
    _signalSub?.cancel();
    _roomDocSubscription?.cancel();
    roomUsers.remove(userID);

    await AgoraService.instance.logoutRoom(roomID);
    _resetState();
    _exiting = false;
    safeNotify();
  }

  Future<void> _handleLiveEnded({bool leaveAgora = true}) async {
    _heartbeatTimer?.cancel();
    _sessionSyncTimer?.cancel();
    _hostAliveTimer?.cancel();
    _reconnectTimeoutTimer?.cancel();
    _reconnectTimeoutTimer = null;
    viewTimer?.cancel();
    _giftTimer?.cancel();
    _broadcastSub?.cancel();
    _signalSub?.cancel();
    _roomDocSubscription?.cancel();
    if (leaveAgora) {
      await AgoraService.instance.logoutRoom(roomID);
    }
    _resetState();
    liveEnded = true;
    safeNotify();
  }

  void _resetState() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _sessionSyncTimer?.cancel();
    _sessionSyncTimer = null;
    _sessionSyncInFlight = false;
    _hostAliveTimer?.cancel();
    _hostAliveTimer = null;
    _hostSeemsAlive = true;
    _lastHeartbeatSeen = null;

    liveEnded = false;
    _loginDone = false;
    isInitializing = false;
    initializationError = null;
    _joinCompleter = null;
    _startedAsHost = false;
    isParticipant = false;
    requestSent = false;
    pendingHostInvite = null;
    activeParticipantIDs.clear();
    joinRequests.clear();
    pendingInvites.clear();
    roomUsers.clear();
    commentList.clear();
    giftList.clear();
    elapsedTime = '00:00';
    _peakViewerCount = 0;
    followingIds.clear();
    liveStartTime = null;
    localView = null;
    giftShow = null;
    _remoteViews.clear();
    _agoraUidToAppId.clear();
    _appIdToAgoraUid.clear();
    _agoraUidToTempKey.clear();
    _profileFetched.clear();
    followersCount.clear();
    globalHeartCount = 0;
  }

  void clearProvider() => _resetState();
}

class ChatModel {
  String? userId, userName, fullName, image, comment;
  ChatModel({
    this.userId,
    this.userName,
    this.fullName,
    this.image,
    this.comment,
  });
}

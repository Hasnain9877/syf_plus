import 'dart:async';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../pages/bottombar.dart';
import '../pages/wallet.dart';
import '../provider/profileprovider.dart';
import '../provider/chatprovider.dart';
import '../webservice/apiservice.dart';
import '/livestream/agora_service.dart';
import '/livestream/live_engagement_sheet.dart';
import '/livestream/live_engagement_service.dart';
import '/livestream/liveuserlistprovider.dart';
import '/livestream/multilivestreamprovider.dart';
import '/utils/color.dart';
import '/utils/constant.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/webservice/socketmanager.dart';
import '/widget/myimage.dart';
import '/widget/mynetworkimg.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/uil.dart';
import 'package:provider/provider.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class MultiUserLive extends StatefulWidget {
  final bool isHost;
  final String roomID;
  final String userID;
  final String userName;
  final String? userImage, isFake;

  const MultiUserLive({
    super.key,
    required this.isFake,
    required this.isHost,
    required this.roomID,
    required this.userID,
    required this.userName,
    required this.userImage,
  });

  @override
  State<MultiUserLive> createState() => _MultiUserLiveState();
}

class _MultiUserLiveState extends State<MultiUserLive>
    with WidgetsBindingObserver {
  late MultiLiveStreamProvider _liveP;
  final TextEditingController _commentCtrl = TextEditingController();
  final ScrollController _giftScrollCtrl = ScrollController();
  io.Socket? _socket;
  final SocketManager _socketManager = SocketManager();
  bool _inited = false;
  final LiveEngagementService _engagement = LiveEngagementService();
  Map<dynamic, dynamic>? _pinnedLiveComment;
  Timer? _engagementRefreshTimer;

  late ProfileProvider profileProvider;

  OverlayEntry? _heartOverlay;

  void _animateHeartFromKey(GlobalKey key) {
    _heartOverlay?.remove();
    _heartOverlay = null;

    final RenderBox? button =
        key.currentContext?.findRenderObject() as RenderBox?;
    if (button == null) return;
    final startOffset = button.localToGlobal(Offset.zero);
    final size = button.size;
    final startCenter = Offset(
      startOffset.dx + size.width / 2,
      startOffset.dy + size.height / 2,
    );

    OverlayState overlayState = Overlay.of(context);
    _heartOverlay = OverlayEntry(
      builder: (context) => _FlyingHeart(
        startPosition: startCenter,
        onComplete: () {
          _heartOverlay?.remove();
          _heartOverlay = null;
        },
      ),
    );
    overlayState.insert(_heartOverlay!);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Lifecycle
  // ─────────────────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WakelockPlus.enable();

    _liveP = Provider.of<MultiLiveStreamProvider>(context, listen: false);
    profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    _giftScrollCtrl.addListener(_onGiftScroll);

    if (widget.isHost) {
      _liveP.roomID = Utils.generateRoomId();
    } else {
      _liveP.roomID = widget.roomID;
    }

    _liveP.isHost = widget.isHost;
    _liveP.userID = widget.userID;
    _liveP.userName = widget.userName;
    _liveP.userImage = widget.userImage ?? "";

    _initAsync();
    _setupSocket();
    _refreshLiveEngagement();
    _engagementRefreshTimer = Timer.periodic(const Duration(seconds: 15), (_) => _refreshLiveEngagement());
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────────────────

  Widget? _getViewForParticipant(
    MultiLiveStreamProvider p,
    String participantId,
  ) {
    // Local user — always return localView
    if (participantId == p.userID) return p.localView;

    // Fast path — UID mapping already resolved via profile_update
    final view = p.remoteViewForUser(participantId);
    if (view != null) return view;

    // Mapping not resolved yet — search allRemoteViews by known agoraUid→appId
    for (final entry in p.allRemoteViews.entries) {
      if (p.appIdForAgoraUid(entry.key) == participantId) {
        return entry.value;
      }
    }

    // profile_update hasn't arrived yet — return the first unmatched remote view.
    final mappedAgoraUids = <int>{};
    for (final id in p.activeParticipantIDs) {
      final uid = p.appIdToAgoraUid[id]; // need to expose this
      if (uid != null) mappedAgoraUids.add(uid);
    }
    for (final entry in p.allRemoteViews.entries) {
      if (!mappedAgoraUids.contains(entry.key)) {
        return entry.value; // first unmapped remote view
      }
    }

    return null;
  }
  Future<void> _initAsync() async {
    if (_inited) return;
    _inited = true;

    try {
      debugPrint('[Live] STEP 1: starting _initAsync');

      if (_liveP.isHost) {
        debugPrint('[Live] STEP 2: calling goLive()');

        final started = await ApiService().goLive(_liveP.roomID);

        debugPrint(
          '[Live] STEP 3: goLive completed: '
              'status=${started.status}, message=${started.message}',
        );

        if (started.status != 200) {
          throw StateError(
            started.message ?? 'Unable to register live room.',
          );
        }
      }

      debugPrint('[Live] STEP 4: calling _liveP.init()');

      await _liveP.init();

      debugPrint('[Live] STEP 5: _liveP.init() completed');
    } catch (e, stackTrace) {
      debugPrint('[Live] initialization failed: $e');
      debugPrint('[Live] STACK TRACE:\n$stackTrace');

      _inited = false;
      _liveP.isInitializing = false;
      _liveP.initializationError =
          e.toString().replaceFirst('Bad state: ', '');

      _liveP.safeNotify();

      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _retryLiveInitialization() async {
    if (_inited) return;
    await _initAsync();
  }

  void _onRetryPressed() {
    _retryLiveInitialization();
  }

  void _setupSocket() {
    _socket = _socketManager.socket;
    if (_socket?.connected != true) return;

    _socketManager.removeListner();
    _socketManager.totalUserCountMulti(provider: _liveP);
    _socketManager.receiveCommentMulti(provider: _liveP);
    _socketManager.receiveGiftMulti(provider: _liveP);
    _socketManager.roomDelete(_liveP.roomID, () {
      AgoraService.instance.logoutRoom(_liveP.roomID);
    });

    if (_liveP.isHost) {
      _socketManager.goLive(_liveP.userID, _liveP.roomID);
      Future.delayed(const Duration(seconds: 3), () {
        if (widget.isFake == "1") {
          _addFakeParticipants();
        }
      });
    } else {
      _socketManager.addView(_liveP.userID, _liveP.roomID);
    }

    _socket?.onDisconnect((_) {
      _reconnectTimer?.cancel();
    _engagementRefreshTimer?.cancel();
      int attempts = 0;
      _reconnectTimer = Timer.periodic(const Duration(seconds: 2), (
        timer,
      ) async {
        attempts++;
        if (_socket?.connected == true) {
          timer.cancel();
          return;
        }
        if (attempts >= 5) {
          timer.cancel();
          if (mounted && !_liveP.liveEnded) {
            _cleanupOnAppExit();
          }
        } else {
          _socket?.connect();
        }
      });
    });

    _socket?.onConnect((_) => _reconnectTimer?.cancel());
  }

  void _addFakeParticipants() {
    const int fakeCount = 19;
    for (int i = 1; i <= fakeCount; i++) {
      final fakeId = 'fake_$i';
      final fakeName = 'Fake User $i';
      if (!_liveP.activeParticipantIDs.contains(fakeId)) {
        _liveP.activeParticipantIDs.add(fakeId);
      }
      if (!_liveP.roomUsers.containsKey(fakeId)) {
        _liveP.roomUsers[fakeId] = {'name': fakeName, 'image': ''};
      }
    }
    _liveP.safeNotify();
  }

  void _onGiftScroll() {
    if (!_giftScrollCtrl.hasClients) return;
    if (_giftScrollCtrl.offset >= _giftScrollCtrl.position.maxScrollExtent &&
        !_giftScrollCtrl.position.outOfRange &&
        (_liveP.currentPage ?? 0) < (_liveP.totalPage ?? 0)) {
      _liveP.setLoadMore(true);
      _liveP.fetchGift((_liveP.currentPage ?? 0) + 1);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    _backgroundTimer?.cancel();
    _reconnectTimer?.cancel();
    _giftScrollCtrl
      ..removeListener(_onGiftScroll)
      ..dispose();
    _commentCtrl.dispose();

    if (!_liveP.isHost && _socket?.connected == true) {
      _socketManager.lessView(_liveP.userID, _liveP.roomID);
    }
    _liveP.leaveRoom();
    super.dispose();
  }

  Timer? _backgroundTimer;
  Timer? _reconnectTimer;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _backgroundTimer?.cancel();
      _backgroundTimer = Timer(const Duration(seconds: 30), () {
        if (mounted && !_liveP.liveEnded) {
          _cleanupOnAppExit();
        }
      });
    } else if (state == AppLifecycleState.resumed) {
      _backgroundTimer?.cancel();
      _backgroundTimer = null;
    }
  }

  Future<void> _cleanupOnAppExit() async {
    if (_liveP.liveEnded) return;
    if (_liveP.isHost) {
      if (_socket?.connected == true && _liveP.isHost) {
        _socketManager.endLive(_liveP.userID, _liveP.roomID);
      }
      await _liveP.endLiveStreaming();
      await AgoraService.instance.destroyEngine();
    } else if (_liveP.isParticipant) {
      _liveP.leaveStage();
    } else {
      _leaveAsViewer();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // End / Leave helpers
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> _endLiveAndExit() async {
    final isHost = _liveP.isHost;
    final liveListP = Provider.of<LiveUserListProvider>(context, listen: false);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: MyText(
          color: white,
          multilanguage: true,
          text: isHost ? 'end_live' : 'leave_live',
          textalign: TextAlign.left,
          fontsizeNormal: Dimens.textExtraBig,
          maxline: 1,
          fontwaight: FontWeight.w700,
          overflow: TextOverflow.ellipsis,
          fontstyle: FontStyle.normal,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MyImage(
              imagePath: 'ic_logout.webp',
              fit: BoxFit.cover,
              height: 80,
              width: 80,
            ),
            const SizedBox(height: 10),
            MyText(
              color: white,
              multilanguage: true,
              text: isHost ? 'stoplivedisc' : 'you_will_leave',
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textSmall,
              maxline: 4,
              fontwaight: FontWeight.w500,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: MyText(
              color: gray,
              multilanguage: true,
              text: 'cancel',
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textTitle,
              maxline: 1,
              fontwaight: FontWeight.w700,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: colorPrimary),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: MyText(
              color: white,
              multilanguage: true,
              text: 'stop',
              textalign: TextAlign.center,
              fontsizeNormal: Dimens.textTitle,
              maxline: 1,
              fontwaight: FontWeight.w600,
              overflow: TextOverflow.ellipsis,
              fontstyle: FontStyle.normal,
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    if (_socket?.connected == true && _liveP.isHost) {
      _socketManager.endLive(_liveP.userID, _liveP.roomID);
    }
    await _liveP.endLiveStreaming();
    await AgoraService.instance.destroyEngine();
    liveListP.getprofile(Constant.userID);
    if (!mounted) return;
    Utils.navigatePage(
      context,
      Bottombar(bottomIndex: 4, userId: Constant.userID, isAd: "0"),
      "",
    );
  }

  Future<void> _leaveAsViewer() async {
    final liveListP = Provider.of<LiveUserListProvider>(context, listen: false);
    if (_socket?.connected == true) {
      _socketManager.lessView(_liveP.userID, _liveP.roomID);
    }
    await _liveP.leaveRoom();
    await AgoraService.instance.destroyEngine();
    liveListP.getprofile(Constant.userID);
    if (!mounted) return;
    Navigator.of(context).pop(); // pop last
  }

  String _formatCoins(int coins) {
    if (coins >= 1000000) {
      return '${(coins / 1000000).toStringAsFixed(2)}M';
    } else if (coins >= 1000) {
      return '${(coins / 1000).toStringAsFixed(1)}K';
    } else {
      return coins.toString();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Build
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> _refreshLiveEngagement() async {
    try {
      final pinned = await _engagement.pinnedComment(_liveP.roomID);
      if (mounted) setState(() => _pinnedLiveComment = pinned);
    } catch (_) {}
  }

  void _openLiveTools() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => LiveEngagementSheet(
        sessionId: _liveP.roomID,
        hostId: widget.isHost ? widget.userID : widget.roomID,
        isHost: widget.isHost,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MultiLiveStreamProvider>(
      builder: (context, p, _) {
        if (p.liveEnded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          });
        }
        return Scaffold(
          backgroundColor: appbgcolor,
          resizeToAvoidBottomInset: false,
          body: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) async {
              if (!didPop) {
                if (p.isHost) {
                  await _endLiveAndExit();
                } else if (p.isParticipant) {
                  await p.leaveStage();
                } else {
                  await _leaveAsViewer();
                }
              }
            },
            child: SafeArea(
              child: KeyedSubtree(
                key: ValueKey(
                  p.participantCount <= 2 ? 'overlay' : 'bottom_comments',
                ),
                child: _buildBody(p),
              ),
            ),
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Layout dispatcher
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildBody(MultiLiveStreamProvider p) {
    final count = p.participantCount;
    if (count <= 2) return _buildBodyWithOverlay(p);
    return _buildBodyWithBottomComments(p);
  }

  Widget _buildBodyWithOverlay(MultiLiveStreamProvider p) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(top: 44, right: 12, child: SafeArea(child:IconButton(onPressed:_openLiveTools,tooltip:'Gift rankings & moderators',icon:const Icon(Icons.emoji_events,color:Colors.amber,size:28)))),
        if (_pinnedLiveComment != null) Positioned(top: 92,left: 14,right: 14,child:SafeArea(child:Container(padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:Colors.black.withOpacity(.65),borderRadius:BorderRadius.circular(12)),child:Row(children:[const Icon(Icons.push_pin,color:Colors.amber,size:18),const SizedBox(width:8),Expanded(child:Text(_pinnedLiveComment!['comment_text']?.toString() ?? '',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w600))),if(widget.isHost)IconButton(onPressed:()async{await _engagement.unpinComment(sessionId:_liveP.roomID,hostId:widget.userID);await _refreshLiveEngagement();},icon:const Icon(Icons.close,color:Colors.white,size:18))])))),
        _buildVideoLayout(p),
        if (p.giftShow != null && p.giftShow!.isNotEmpty) _buildGiftOverlay(p),
        if (p.pendingHostInvite != null) _buildInviteOverlay(p),
        if (p.isHost && p.joinRequests.isNotEmpty) _buildJoinRequestBadge(p),
        if (p.initializationError != null && p.localView == null)
          Positioned.fill(
            child: Container(
              color: Colors.black87,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.videocam_off_rounded, color: Colors.white70, size: 54),
                  const SizedBox(height: 16),
                  Text(
                    p.initializationError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                  onPressed: _onRetryPressed,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry live'),
                  ),
                ],
              ),
            ),
          ),
        Positioned(top: 0, left: 0, right: 0, child: _buildTopBar(p)),
        if (p.isHost || p.isParticipant)
          Positioned(top: 80, left: 12, child: _buildControlButtons(p)),
        if (!p.isHost && !p.isParticipant && p.pendingHostInvite == null)
          Positioned(top: 80, right: 12, child: _buildJoinRequestButton(p)),
        Positioned(
          left: 0,
          bottom: 76 + keyboardHeight,
          right: MediaQuery.sizeOf(context).width * 0.4,
          child: _buildCommentList(p),
        ),
        Positioned(
          bottom: keyboardHeight,
          left: 12,
          right: 12,
          child: SafeArea(top: false, child: _buildCommentInput(p)),
        ),
      ],
    );
  }

  Widget _buildBodyWithBottomComments(MultiLiveStreamProvider p) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Stack(
      fit: StackFit.expand,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: keyboardHeight),
          child: Column(
            children: [
              Expanded(child: _buildVideoLayout(p)),
              const SizedBox(height: 16),
              if (p.commentList.isNotEmpty) _buildCommentList(p),
              const SizedBox(height: 8),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: _buildCommentInput(p),
                ),
              ),
            ],
          ),
        ),
        if (p.giftShow != null && p.giftShow!.isNotEmpty) _buildGiftOverlay(p),
        if (p.pendingHostInvite != null) _buildInviteOverlay(p),
        if (p.isHost && p.joinRequests.isNotEmpty) _buildJoinRequestBadge(p),
        if (p.initializationError != null && p.localView == null)
          Positioned.fill(
            child: Container(
              color: Colors.black87,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.videocam_off_rounded, color: Colors.white70, size: 54),
                  const SizedBox(height: 16),
                  Text(
                    p.initializationError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _onRetryPressed,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry live'),
                  ),
                ],
              ),
            ),
          ),
        Positioned(top: 0, left: 0, right: 0, child: _buildTopBar(p)),
        if (p.isHost || p.isParticipant)
          Positioned(top: 80, left: 12, child: _buildControlButtons(p)),
        if (!p.isHost && !p.isParticipant && p.pendingHostInvite == null)
          Positioned(top: 80, right: 12, child: _buildJoinRequestButton(p)),
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Video layout
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildVideoLayout(MultiLiveStreamProvider p) {
    final count = p.participantCount;
    Widget child;
    if (count == 0) {
      child = _buildPlaceholder(
        widget.isHost ? 'Starting live...' : 'Joining live...',
        '',
      );
    } else if (count == 1) {
      child = _buildSoloLayout(p);
    } else if (count == 2) {
      child = _buildDuoLayout(p);
    } else if (count == 3) {
      child = _buildTrioLayout(p);
    } else if (count == 4) {
      child = _buildQuadLayout(p);
    } else {
      child = _buildLargeGridLayout(p);
    }
    return KeyedSubtree(key: ValueKey(p.layoutMode), child: child);
  }

  Widget _buildLargeGridLayout(MultiLiveStreamProvider p) {
    final participants = List<String>.from(p.activeParticipantIDs);
    final count = participants.length;
    int crossAxisCount = 2;
    if (count <= 6) {
      crossAxisCount = 2;
    } else if (count <= 9) {
      crossAxisCount = 3;
    } else if (count <= 15) {
      crossAxisCount = 4;
    } else {
      crossAxisCount = 5;
    }
    final childAspectRatio = count <= 6
        ? 1.15
        : count <= 9
        ? 0.75
        : count <= 15
        ? 0.55
        : 0.57;

    return Center(
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: childAspectRatio.toDouble(),
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
        ),
        itemCount: participants.length,
        itemBuilder: (ctx, idx) {
          final uid = participants[idx];
          final view = _getViewForParticipant(p, uid);
          final coins = p.totalCoinsReceived[uid] ?? 0;
          final name =
              p.roomUsers[uid]?['name'] ??
              (uid == p.userID ? p.userName : 'Guest');
          final image = p.roomUsers[uid]?['image'] ?? p.userImage;
          final isHost = idx == 0;
          return _videoCell(
            key: ValueKey('grid_$uid'),
            view: view,
            label: name,
            image: image,
            placeholder: isHost ? 'Host' : 'Guest',
            showLabel: true,
            coins: coins,
            isHost: isHost,
            p: p,
            userId: uid,
            onTap: () => _onParticipantTap(uid),
          );
        },
      ),
    );
  }

  Widget _buildSoloLayout(MultiLiveStreamProvider p) {
    if (p.activeParticipantIDs.isEmpty) {
      return _buildPlaceholder('Waiting...', '');
    }
    final participantId = p.activeParticipantIDs.first;
    final view = _getViewForParticipant(p, participantId);
    final coins = p.totalCoinsReceived[participantId] ?? 0;
    final name =
        p.roomUsers[participantId]?['name'] ?? (p.isHost ? p.userName : 'Live');
    final image = p.roomUsers[participantId]?['image'] ?? p.userImage;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _videoCell(
        key: const ValueKey('solo'),
        view: view,
        label: name,
        image: image,
        placeholder: participantId == p.userID ? 'Host' : 'Live',
        showLabel: true,
        coins: coins,
        userId: p.userID,
        fromBottom: 50,
        p: p,
        onTap: () => _onParticipantTap(participantId),
      ),
    );
  }

  Widget _buildDuoLayout(MultiLiveStreamProvider p) {
    if (p.activeParticipantIDs.length < 2) {
      return _buildPlaceholder('Waiting for participants...', '');
    }
    final hostId = p.activeParticipantIDs.first;
    final guestId = p.activeParticipantIDs.last;
    final hostView = _getViewForParticipant(p, hostId);
    final guestView = _getViewForParticipant(p, guestId);
    final hostCoins = p.totalCoinsReceived[hostId] ?? 0;
    final guestCoins = p.totalCoinsReceived[guestId] ?? 0;
    final hostName = p.roomUsers[hostId]?['name'] ?? 'Host';
    final hostImage = p.roomUsers[hostId]?['image'] ?? '';
    final guestName = p.roomUsers[guestId]?['name'] ?? 'Guest';
    final guestImage = p.roomUsers[guestId]?['image'] ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _videoBorder(
            child: _videoCell(
              key: const ValueKey('duo_host'),
              view: hostView,
              label: hostName,
              image: hostImage,
              placeholder: 'Host',
              showLabel: true,
              coins: hostCoins,
              isHost: true,
              userId: hostId,
              p: p,
              onTap: () => _onParticipantTap(hostId),
            ),
            color: colorPrimary,
          ),
        ),
        const SizedBox(width: 2),
        Expanded(
          child: _videoBorder(
            child: _videoCell(
              key: const ValueKey('duo_guest'),
              view: guestView,
              label: guestName,
              image: guestImage,
              placeholder: 'Guest',
              showLabel: true,
              coins: guestCoins,
              fromBottom: 50,
              userId: guestId,
              p: p,
              onTap: () => _onParticipantTap(guestId),
            ),
            color: blue,
          ),
        ),
      ],
    );
  }

  Widget _buildTrioLayout(MultiLiveStreamProvider p) {
    if (p.activeParticipantIDs.length < 3) {
      return _buildPlaceholder('Waiting for more participants...', '');
    }
    final hostId = p.activeParticipantIDs[0];
    final guest1Id = p.activeParticipantIDs[1];
    final guest2Id = p.activeParticipantIDs[2];
    final hostView = _getViewForParticipant(p, hostId);
    final guest1View = _getViewForParticipant(p, guest1Id);
    final guest2View = _getViewForParticipant(p, guest2Id);
    final hostCoins = p.totalCoinsReceived[hostId] ?? 0;
    final guest1Coins = p.totalCoinsReceived[guest1Id] ?? 0;
    final guest2Coins = p.totalCoinsReceived[guest2Id] ?? 0;
    final hostName = p.roomUsers[hostId]?['name'] ?? 'Host';
    final hostImage = p.roomUsers[hostId]?['image'] ?? '';
    final guest1Name = p.roomUsers[guest1Id]?['name'] ?? 'Guest';
    final guest1Image = p.roomUsers[guest1Id]?['image'] ?? '';
    final guest2Name = p.roomUsers[guest2Id]?['name'] ?? 'Guest';
    final guest2Image = p.roomUsers[guest2Id]?['image'] ?? '';
    return Column(
      children: [
        Expanded(
          flex: 6,
          child: _videoBorder(
            child: _videoCell(
              key: const ValueKey('trio_host'),
              view: hostView,
              label: hostName,
              image: hostImage,
              placeholder: 'Host',
              showLabel: true,
              coins: hostCoins,
              isHost: true,
              userId: hostId,
              p: p,
              onTap: () => _onParticipantTap(hostId),
            ),
            color: colorPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Expanded(
          flex: 4,
          child: Row(
            children: [
              Expanded(
                child: _videoBorder(
                  child: _videoCell(
                    key: const ValueKey('trio_g1'),
                    view: guest1View,
                    label: guest1Name,
                    image: guest1Image,
                    placeholder: 'Guest',
                    showLabel: true,
                    coins: guest1Coins,
                    userId: guest1Id,
                    p: p,
                    onTap: () => _onParticipantTap(guest1Id),
                  ),
                  color: blue,
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: _videoBorder(
                  child: _videoCell(
                    key: const ValueKey('trio_g2'),
                    view: guest2View,
                    label: guest2Name,
                    image: guest2Image,
                    placeholder: 'Guest',
                    showLabel: true,
                    coins: guest2Coins,
                    userId: guest2Id,
                    p: p,
                    onTap: () => _onParticipantTap(guest2Id),
                  ),
                  color: green,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuadLayout(MultiLiveStreamProvider p) {
    final participantIds = List<String>.from(p.activeParticipantIDs);
    if (participantIds.isEmpty) return _buildPlaceholder('No participants', '');
    final colors = [colorPrimary, blue, green, Colors.orange];
    while (participantIds.length < 4) {
      participantIds.add('');
    }
    if (participantIds.length > 4) {
      participantIds.removeRange(4, participantIds.length);
    }
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(child: _quadCell(p, participantIds[0], colors[0], 0)),
              const SizedBox(width: 2),
              Expanded(child: _quadCell(p, participantIds[1], colors[1], 1)),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Expanded(
          child: Row(
            children: [
              Expanded(child: _quadCell(p, participantIds[2], colors[2], 2)),
              const SizedBox(width: 2),
              Expanded(child: _quadCell(p, participantIds[3], colors[3], 3)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quadCell(
    MultiLiveStreamProvider p,
    String? participantId,
    Color color,
    int index,
  ) {
    if (participantId == null || participantId.isEmpty) {
      return _videoBorder(
        child: Container(color: Colors.black),
        color: color,
      );
    }
    final view = _getViewForParticipant(p, participantId);
    final coins = p.totalCoinsReceived[participantId] ?? 0;
    final name =
        p.roomUsers[participantId]?['name'] ??
        (participantId == p.userID ? p.userName : 'Guest');
    final image = p.roomUsers[participantId]?['image'] ?? p.userImage;
    return _videoBorder(
      child: _videoCell(
        key: ValueKey('quad_$index'),
        view: view,
        label: name,
        image: image,
        placeholder: index == 0 ? 'Host' : 'Guest',
        showLabel: true,
        coins: coins,
        isHost: index == 0,
        userId: p.roomUsers[participantId]?['userI'] ?? p.userID,
        p: p,
        onTap: () => _onParticipantTap(participantId),
      ),
      color: color,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Video cell with tap support
  // ─────────────────────────────────────────────────────────────────────────
  Widget _videoCell({
    required Key key,
    required Widget? view,
    required String label,
    required String image,
    required String placeholder,
    required String userId,
    required bool showLabel,
    required int coins,
    bool isHost = false,
    double fromBottom = 10,
    required MultiLiveStreamProvider p,
    VoidCallback? onTap,
  }) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: view != null
          ? GestureDetector(
              key: key,
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SizedBox.expand(child: view),
                  if (showLabel)
                    Positioned(
                      bottom: fromBottom,
                      right: 3,
                      child: _participantLabel(
                        label,
                        image,
                        coins,
                        isHost: isHost,
                        provider: p,
                        userId: userId,
                      ),
                    ),
                ],
              ),
            )
          : _buildPlaceholder(placeholder, image, key: key),
    );
  }

  Widget _videoBorder({
    required Widget child,
    required Color color,
    double? width,
    double? height,
  }) {
    return Container(
      height: height ?? MediaQuery.sizeOf(context).height,
      width: width ?? MediaQuery.sizeOf(context).width,
      decoration: BoxDecoration(border: Border.all(color: color, width: 0.6)),
      child: child,
    );
  }

  Widget _participantLabel(
    String name,
    String image,
    int coins, {
    bool isHost = false,
    required MultiLiveStreamProvider provider,
    required String userId,
  }) {
    final isFollowing = provider.isFollowing(userId);
    final followers = provider.followersCount[userId] ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.black.withValues(alpha: 0.75),
            Colors.black.withValues(alpha: 0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isHost ? colorPrimary : Colors.white24,
          width: isHost ? 1.2 : 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: isHost ? colorPrimary.withValues(alpha: 0.4) : Colors.black38,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar
          if (image.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: MyNetworkImage(
                imagePath: image,
                height: 32,
                width: 32,
                fit: BoxFit.cover,
              ),
            )
          else
            Container(
              height: 32,
              width: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white12,
              ),
              child: const Icon(Icons.person, size: 18, color: Colors.white54),
            ),
          const SizedBox(width: 10),

          // Info column
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Name + host badge + follow button
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isHost) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [colorPrimary, Color(0xFFE65C00)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'HOST',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                  if (!isFollowing && userId != provider.userID) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        provider.toggleFollow(userId, name, context);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: colorPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              // Row with followers and coins
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Followers icon + count
                  const Icon(
                    Icons.people_alt_outlined,
                    size: 11,
                    color: Colors.white70,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    _formatCount(followers),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Coins icon + count
                  const Icon(
                    Icons.monetization_on,
                    size: 11,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    _formatCoins(coins),
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(2)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(2)}K';
    return count.toString();
  }

  Widget _buildPlaceholder(String label, String image, {Key? key}) {
    return Container(
      key: key,
      width: MediaQuery.sizeOf(context).width,
      color: const Color(0xFF1C1C1E),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (image.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: MyNetworkImage(
                imagePath: image,
                height: 56,
                width: 56,
                fit: BoxFit.cover,
              ),
            )
          else
            const Icon(Icons.person, color: Colors.white38, size: 48),
          const SizedBox(height: 8),
          MyText(
            color: gray,
            multilanguage: false,
            text: label,
            textalign: TextAlign.center,
            fontsizeNormal: Dimens.textSmall,
            maxline: 1,
            fontwaight: FontWeight.w500,
            overflow: TextOverflow.ellipsis,
            fontstyle: FontStyle.normal,
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Top bar
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTopBar(MultiLiveStreamProvider p) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          margin: const EdgeInsets.all(6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withValues(alpha: 0.75),
                Colors.black.withValues(alpha: 0.5),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: Colors.white24, width: 0.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              _buildHostCard(p),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    InkWell(
                      onTap: p.isHost
                          ? () => _showAudienceSheet(p, true)
                          : null,
                      child: _buildStatChip(
                        icon: Icons.visibility,
                        label: Utils.kmbGenerator(p.viewerCount),
                        color: colorPrimary,
                      ),
                    ),
                    _buildStatChip(
                      icon: Icons.favorite,
                      label: _formatCount(p.globalHeartCount),
                      color: Colors.red,
                      iconColor: Colors.red,
                    ),
                    if ((p.totalCoinsReceived[p.userID] ?? 0) > 0 || p.isHost)
                      _buildStatChip(
                        icon: Icons.monetization_on,
                        label: _formatCoins(
                          p.totalCoinsReceived[p.userID] ?? 0,
                        ),
                        color: Colors.amber,
                        iconColor: Colors.amber,
                      ),
                    if (widget.isHost)
                      _buildStatChip(
                        icon: Icons.mic,
                        label: '${p.participantCount}/$kMultiMaxParticipants',
                        color: Colors.white54,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _buildCloseButton(p),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHostCard(MultiLiveStreamProvider p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2A2A2A), Color(0xFF1A1A1A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: colorPrimary, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: MyNetworkImage(
              imagePath: widget.userImage,
              height: 28,
              width: 28,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                p.userName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                p.elapsedTime,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required Color color,
    Color? iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: iconColor ?? color),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCloseButton(MultiLiveStreamProvider p) {
    return GestureDetector(
      onTap: () async {
        if (p.isHost) {
          await _endLiveAndExit();
        } else if (p.isParticipant) {
          await p.leaveStage();
        } else {
          await _leaveAsViewer();
        }
      },
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF6B6B), Color(0xFFE63946)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.redAccent.withValues(alpha: 0.4),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(Icons.close, color: Colors.white, size: 16),
      ),
    );
  }

  void _shareLiveLink(String roomId) {
    final shareableLink = 'https://sautiyafaraja.com/live/$roomId';
    final chatProvider = context.read<ChatProvider>();
    chatProvider.clearProviderShare();
    final conversations = chatProvider.getConversation(Constant.firebaseId ?? '');

    Utils.showShareModelSheet(
      context: context,
      conversationFuture: conversations,
      contentType: 'live',
      url: shareableLink,
      messageType: TypeMessage.text,
      name: widget.userName,
      videoThumb: widget.userImage ?? '',
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Control buttons
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildControlButtons(MultiLiveStreamProvider p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _iconButton(
          icon: p.isMicOn ? Icons.mic : Icons.mic_off,
          onTap: p.onSwitchMic,
        ),
        const SizedBox(height: 8),
        _iconButton(
          icon: p.isCameraOn ? Icons.videocam : Icons.videocam_off,
          onTap: p.onToggleCamera,
        ),
        const SizedBox(height: 8),
        _iconButton(
          customChild: Iconify(Uil.camera_change, size: 20, color: white),
          onTap: p.onSwitchCamera,
        ),
        if (!p.isHost && p.isParticipant) ...[
          const SizedBox(height: 8),
          _iconButton(
            icon: Icons.exit_to_app,
            onTap: () async => await p.leaveStage(),
          ),
        ],
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Join request button / badge
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildJoinRequestButton(MultiLiveStreamProvider p) {
    if (!p.canAcceptMore) {
      return _chip('Live Full', color: Colors.black54);
    }
    return InkWell(
      onTap: p.requestSent ? null : p.sendJoinRequest,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: p.requestSent ? Colors.black54 : colorPrimary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: MyText(
          color: white,
          multilanguage: true,
          text: p.requestSent ? 'requested' : 'request_pk',
          textalign: TextAlign.center,
          fontsizeNormal: Dimens.textSmall,
          maxline: 1,
          fontwaight: FontWeight.w600,
          overflow: TextOverflow.ellipsis,
          fontstyle: FontStyle.normal,
        ),
      ),
    );
  }

  Widget _buildJoinRequestBadge(MultiLiveStreamProvider p) {
    return Positioned(
      top: 130,
      right: 12,
      child: GestureDetector(
        onTap: () => _showAudienceSheet(p, true),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: colorPrimary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.person_add, color: Colors.white, size: 16),
              const SizedBox(width: 4),
              MyText(
                color: white,
                multilanguage: false,
                text: '${p.joinRequests.length}',
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textSmall,
                maxline: 1,
                fontwaight: FontWeight.w700,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Invite overlay
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildInviteOverlay(MultiLiveStreamProvider p) {
    final invite = p.pendingHostInvite!;
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        alignment: Alignment.center,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1C1C1E),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.live_tv, color: colorPrimary, size: 40),
              const SizedBox(height: 12),
              MyText(
                color: white,
                multilanguage: false,
                text: '${invite.hostName} invited you to join the live!',
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textTitle,
                maxline: 3,
                fontwaight: FontWeight.w600,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white38),
                      ),
                      onPressed: p.declineHostInvite,
                      child: MyText(
                        color: white,
                        multilanguage: true,
                        text: 'cancel',
                        textalign: TextAlign.center,
                        fontsizeNormal: Dimens.textTitle,
                        maxline: 1,
                        fontwaight: FontWeight.w500,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorPrimary,
                      ),
                      onPressed: p.acceptHostInvite,
                      child: MyText(
                        color: white,
                        multilanguage: false,
                        text: 'Join',
                        textalign: TextAlign.center,
                        fontsizeNormal: Dimens.textTitle,
                        maxline: 1,
                        fontwaight: FontWeight.w700,
                        overflow: TextOverflow.ellipsis,
                        fontstyle: FontStyle.normal,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Gift overlay
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildGiftOverlay(MultiLiveStreamProvider p) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      bottom: 0,
      child: Center(
        child: IgnorePointer(
          child: MyNetworkImage(
            imagePath: p.giftShow ?? '',
            height: 180,
            width: 180,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Comment list – REVERTED to original (no shadow, no background)
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildCommentList(MultiLiveStreamProvider p) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.2,
      child: SingleChildScrollView(
        controller: p.scrollController,
        child: Column(
          children: p.commentList
              .map(
                (c) => _commentItem(
                  c.userName ?? '',
                  c.comment ?? '',
                  c.image ?? '',
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget _commentItem(String userName, String comment, String image) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: MyNetworkImage(
              imagePath: image,
              width: 32,
              height: 32,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MyText(
                  text: userName,
                  color: Colors.white70,
                  multilanguage: false,
                  fontsizeNormal: Dimens.textSmall,
                  fontwaight: FontWeight.w700,
                  textalign: TextAlign.left,
                  maxline: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                MyText(
                  text: comment,
                  color: white,
                  multilanguage: false,
                  fontsizeNormal: Dimens.textMedium,
                  fontwaight: FontWeight.w400,
                  textalign: TextAlign.left,
                  maxline: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  final GlobalKey _heartButtonKey = GlobalKey();

  void _animateHeartButton() async {
    // optional visual feedback
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onTap,
    Color? color,
  }) {
    return Container(
      width: 44,
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: Colors.white10,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24, width: 0.5),
      ),
      child: IconButton(
        icon: Icon(icon, color: color ?? Colors.white, size: 22),
        onPressed: onTap,
        splashRadius: 20,
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildCommentInput(MultiLiveStreamProvider p) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 45,
            child: TextFormField(
              controller: _commentCtrl,
              onTapOutside: (event) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.send,
              style: const TextStyle(fontSize: 14, color: Colors.white),
              maxLength: 100,
              onFieldSubmitted: (_) => _submitComment(p),
              decoration: InputDecoration(
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                hintText: 'Add a comment…',
                hintStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                filled: true,
                fillColor: Colors.black45,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white70, size: 18),
                  onPressed: () => _submitComment(p),
                ),
              ),
            ),
          ),
        ),
        GestureDetector(
          key: _heartButtonKey,
          onTap: () {
            _animateHeartFromKey(_heartButtonKey);
            _liveP.incrementHeartCount();
            _animateHeartButton();
          },
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 1.0, end: 1.0),
            duration: const Duration(milliseconds: 200),
            builder: (context, scale, child) {
              return Transform.scale(
                scale: scale,
                child: Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF6B6B), Color(0xFFE63946)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.redAccent.withValues(alpha: 0.5),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.favorite,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              );
            },
            onEnd: () {},
          ),
        ),
        if (!p.isHost) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              p.getProfile(Constant.userID);
              p.fetchGift(0);
              _openGiftSheet(); // default, no target selected
            },
            child: Iconify(Uil.gift, size: 28, color: Colors.white),
          ),
        ],
        const SizedBox(width: 8),
        _buildIconButton(
          icon: Icons.share,
          onTap: () => _shareLiveLink(p.roomID),
          color: Colors.white,
        ),
      ],
    );
  }

  void _submitComment(MultiLiveStreamProvider p) {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    p.sendChatComment(text);
    _commentCtrl.clear();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Gift sheet with optional target selection
  // ─────────────────────────────────────────────────────────────────────────
  void _openGiftSheet({String? targetUserId}) async {
    final participants = await _liveP.getGiftTargets();
    if (participants.isEmpty || !mounted) return;

    // Determine initial target: if targetUserId provided and exists in participants, use it; else first
    String selectedTargetId =
        targetUserId != null && participants.any((p) => p['id'] == targetUserId)
        ? targetUserId
        : participants.first['id']!;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateSheet) => Consumer<MultiLiveStreamProvider>(
          builder: (ctx, lp, _) {
            final liveParticipants = lp.activeParticipantIDs.map((id) {
              final name =
                  lp.roomUsers[id]?['name'] ??
                  (id == lp.userID ? lp.userName : 'User');
              final image =
                  lp.roomUsers[id]?['image'] ??
                  (id == lp.userID ? lp.userImage : '');
              return {'id': id, 'name': name, 'image': image};
            }).toList();

            // If selected target is no longer in participants, reset to first
            if (!liveParticipants.any((p) => p['id'] == selectedTargetId)) {
              selectedTargetId = liveParticipants.isNotEmpty
                  ? liveParticipants.first['id']!
                  : '';
            }

            return Container(
              height: MediaQuery.sizeOf(context).height * 0.66,
              decoration: const BoxDecoration(
                color: Color(0xFF1C1C1E),
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _sheetHandle(),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: MyText(
                            color: white,
                            multilanguage: false,
                            text: 'Send a Gift',
                            textalign: TextAlign.left,
                            fontsizeNormal: Dimens.textTitle,
                            maxline: 1,
                            fontwaight: FontWeight.w700,
                          ),
                        ),
                        MyText(
                          color: Colors.amber,
                          multilanguage: false,
                          text:
                              '🪙 ${(lp.profileModel.result?.isNotEmpty == true ? lp.profileModel.result!.first.walletBalance : null) ?? 0}',
                          textalign: TextAlign.center,
                          fontsizeNormal: Dimens.textMedium,
                          maxline: 1,
                          fontwaight: FontWeight.w700,
                        ),
                      ],
                    ),
                  ),
                  // Target participant selector
                  Container(
                    height: 70,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: liveParticipants.length,
                      separatorBuilder: (_, ind) => const SizedBox(width: 12),
                      itemBuilder: (ctx, idx) {
                        final pt = liveParticipants[idx];
                        final isSelected = pt['id'] == selectedTargetId;
                        return GestureDetector(
                          onTap: () =>
                              setStateSheet(() => selectedTargetId = pt['id']!),
                          child: Column(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: isSelected
                                      ? Border.all(
                                          color: colorPrimary,
                                          width: 2,
                                        )
                                      : null,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(30),
                                  child: MyNetworkImage(
                                    imagePath: pt['image']!,
                                    height: 44,
                                    width: 44,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              MyText(
                                color: isSelected
                                    ? colorPrimary
                                    : Colors.white70,
                                multilanguage: false,
                                text: pt['name']!,
                                textalign: TextAlign.center,
                                fontsizeNormal: Dimens.textExtraSmall,
                                maxline: 1,
                                fontwaight: FontWeight.w500,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  // Gift grid
                  Expanded(
                    child: lp.giftloading && lp.giftList.isEmpty
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: colorPrimary,
                            ),
                          )
                        : GridView.builder(
                            controller: _giftScrollCtrl,
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 4,
                                  mainAxisSpacing: 10,
                                  crossAxisSpacing: 10,
                                  childAspectRatio: 0.85,
                                ),
                            itemCount: lp.giftList.length,
                            itemBuilder: (ctx, i) {
                              final gift = lp.giftList[i];
                              return GestureDetector(
                                onTap: () async {
                                  if (Utils.checkLoginUser(context)) {
                                    final rawBalance =
                                        ((lp.profileModel.result?.length ?? 0) >
                                            0)
                                        ? (lp
                                                  .profileModel
                                                  .result?[0]
                                                  .walletBalance
                                                  .toString() ??
                                              "")
                                        : "0";
                                    final walletBalance =
                                        num.tryParse(rawBalance) ?? 0;
                                    final giftPrice =
                                        num.tryParse(gift.price.toString()) ??
                                        0;
                                    if (walletBalance >= giftPrice) {
                                      Navigator.pop(ctx);
                                      await lp.sendGift(
                                        coins: gift.price ?? 0,
                                        url: gift.image ?? '',
                                        giftId: gift.id.toString(),
                                        targetUserId: selectedTargetId,
                                      );
                                      if (_socketManager.socket?.connected ==
                                          true) {
                                        _socketManager.socket?.emit(
                                          'gift_log',
                                          {
                                            "user_id": lp.userID,
                                            "room_id": lp.roomID,
                                            "gift_id": gift.id,
                                            "target_user_id": selectedTargetId,
                                            "coins": gift.price ?? 0,
                                          },
                                        );
                                      }
                                    } else {
                                      Utils.navigatePage(
                                        context,
                                        Wallet(),
                                        "2",
                                      );
                                    }
                                  }
                                },
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: MyNetworkImage(
                                          imagePath: gift.image ?? '',
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    MyText(
                                      color: white,
                                      multilanguage: false,
                                      text: gift.name ?? '',
                                      textalign: TextAlign.center,
                                      fontsizeNormal: Dimens.textExtraSmall,
                                      maxline: 1,
                                      fontwaight: FontWeight.w500,
                                    ),
                                    MyText(
                                      color: Colors.amber,
                                      multilanguage: false,
                                      text: '🪙 ${gift.price ?? 0}',
                                      textalign: TextAlign.center,
                                      fontsizeNormal: Dimens.textExtraSmall,
                                      maxline: 1,
                                      fontwaight: FontWeight.w600,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Participant tap handler
  // ─────────────────────────────────────────────────────────────────────────
  void _onParticipantTap(String userId) {
    // Open gift sheet with this user preselected
    _openGiftSheet(targetUserId: userId);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Audience sheet
  // ─────────────────────────────────────────────────────────────────────────
  void _showAudienceSheet(MultiLiveStreamProvider p, bool isView) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Consumer<MultiLiveStreamProvider>(
        builder: (ctx, lp, _) {
          final viewers = lp.roomUsers.entries
              .where(
                (e) =>
                    !lp.activeParticipantIDs.contains(e.key) &&
                    e.key != lp.userID,
              )
              .toList();
          final requests = lp.joinRequests.toList();
          final participants = lp.activeParticipantIDs
              .where((id) => id != lp.userID)
              .toList();
          return Container(
            height: MediaQuery.sizeOf(context).height * 0.65,
            decoration: const BoxDecoration(
              color: Color(0xFF1C1C1E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 8),
                _sheetHandle(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: MyText(
                          color: white,
                          multilanguage: false,
                          text: 'Manage Live (${lp.roomUsers.length})',
                          textalign: TextAlign.left,
                          fontsizeNormal: Dimens.textTitle,
                          maxline: 1,
                          fontwaight: FontWeight.w700,
                          overflow: TextOverflow.ellipsis,
                          fontstyle: FontStyle.normal,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white70),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: isView
                      ? DefaultTabController(
                          length: 2,
                          child: Column(
                            children: [
                              TabBar(
                                labelColor: colorPrimary,
                                unselectedLabelColor: Colors.white54,
                                indicatorColor: colorPrimary,
                                tabs: [
                                  Tab(
                                    child: MyText(
                                      color: white,
                                      multilanguage: false,
                                      text: 'Requests (${requests.length})',
                                      textalign: TextAlign.center,
                                      fontsizeNormal: Dimens.textSmall,
                                      maxline: 1,
                                      fontwaight: FontWeight.w600,
                                      overflow: TextOverflow.ellipsis,
                                      fontstyle: FontStyle.normal,
                                    ),
                                  ),
                                  Tab(
                                    child: MyText(
                                      color: white,
                                      multilanguage: false,
                                      text: 'Audience (${viewers.length})',
                                      textalign: TextAlign.center,
                                      fontsizeNormal: Dimens.textSmall,
                                      maxline: 1,
                                      fontwaight: FontWeight.w600,
                                      overflow: TextOverflow.ellipsis,
                                      fontstyle: FontStyle.normal,
                                    ),
                                  ),
                                ],
                              ),
                              Expanded(
                                child: TabBarView(
                                  children: [
                                    _requestsList(ctx, lp, requests),
                                    _viewersList(ctx, lp, viewers),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            MyText(
                              color: white,
                              multilanguage: false,
                              text: 'On Stage (${participants.length})',
                              textalign: TextAlign.center,
                              fontsizeNormal: Dimens.textSmall,
                              maxline: 1,
                              fontwaight: FontWeight.w600,
                              overflow: TextOverflow.ellipsis,
                              fontstyle: FontStyle.normal,
                            ),
                            Expanded(
                              child: _participantsList(ctx, lp, participants),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _requestsList(
    BuildContext ctx,
    MultiLiveStreamProvider lp,
    List<String> requests,
  ) {
    if (requests.isEmpty) return _emptyTabHint('No join requests');
    return ListView.separated(
      itemCount: requests.length,
      separatorBuilder: (_, ind) =>
          const Divider(height: 1, color: Colors.white12),
      itemBuilder: (ctx, i) {
        final uid = requests[i];
        final name = lp.roomUsers[uid]?['name'] ?? uid;
        final image = lp.roomUsers[uid]?['image'] ?? '';
        return ListTile(
          leading: _userAvatar(image),
          title: MyText(
            color: white,
            multilanguage: false,
            text: name,
            textalign: TextAlign.left,
            fontsizeNormal: Dimens.textMedium,
            maxline: 1,
            fontwaight: FontWeight.w500,
            overflow: TextOverflow.ellipsis,
            fontstyle: FontStyle.normal,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () async => await lp.acceptJoinRequest(uid),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorPrimary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: MyText(
                    color: white,
                    multilanguage: false,
                    text: 'Accept',
                    textalign: TextAlign.center,
                    fontsizeNormal: Dimens.textSmall,
                    maxline: 1,
                    fontwaight: FontWeight.w600,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () async => await lp.declineJoinRequest(uid),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: secondGray,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: MyText(
                    color: white,
                    multilanguage: false,
                    text: 'Decline',
                    textalign: TextAlign.center,
                    fontsizeNormal: Dimens.textSmall,
                    maxline: 1,
                    fontwaight: FontWeight.w500,
                    overflow: TextOverflow.ellipsis,
                    fontstyle: FontStyle.normal,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _participantsList(
    BuildContext ctx,
    MultiLiveStreamProvider lp,
    List<String> participants,
  ) {
    if (participants.isEmpty) return _emptyTabHint('No guests on stage yet');
    return ListView.separated(
      itemCount: participants.length,
      separatorBuilder: (_, ind) =>
          const Divider(height: 1, color: Colors.white12),
      itemBuilder: (ctx, i) {
        final uid = participants[i];
        final name = lp.roomUsers[uid]?['name'] ?? uid;
        final image = lp.roomUsers[uid]?['image'] ?? '';
        return ListTile(
          leading: _userAvatar(image),
          title: MyText(
            color: white,
            multilanguage: false,
            text: name,
            textalign: TextAlign.left,
            fontsizeNormal: Dimens.textMedium,
            maxline: 1,
            fontwaight: FontWeight.w500,
            overflow: TextOverflow.ellipsis,
            fontstyle: FontStyle.normal,
          ),
          subtitle: MyText(
            color: colorPrimary,
            multilanguage: false,
            text: 'On Stage',
            textalign: TextAlign.left,
            fontsizeNormal: Dimens.textExtraSmall,
            maxline: 1,
            fontwaight: FontWeight.w500,
            overflow: TextOverflow.ellipsis,
            fontstyle: FontStyle.normal,
          ),
          trailing: GestureDetector(
            onTap: () async => await lp.kickParticipant(uid),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: colorPrimary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: colorPrimary.withValues(alpha: 0.4)),
              ),
              child: MyText(
                color: colorPrimary,
                multilanguage: false,
                text: 'Remove',
                textalign: TextAlign.center,
                fontsizeNormal: Dimens.textSmall,
                maxline: 1,
                fontwaight: FontWeight.w600,
                overflow: TextOverflow.ellipsis,
                fontstyle: FontStyle.normal,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _viewersList(
    BuildContext ctx,
    MultiLiveStreamProvider lp,
    //  List<MapEntry<String, Map<String, String>>> viewers,
    List<MapEntry<String, Map<String, String>>> viewers,
  ) {
    if (viewers.isEmpty) return _emptyTabHint('No viewers yet');
    return ListView.separated(
      itemCount: viewers.length,
      separatorBuilder: (_, ind) =>
          const Divider(height: 1, color: Colors.white12),
      itemBuilder: (ctx, i) {
        final uid = viewers[i].key;
        final name = viewers[i].value['name'] ?? uid;
        final image = viewers[i].value['image'] ?? '';
        final invited = lp.pendingInvites.contains(uid);
        return ListTile(
          leading: _userAvatar(image),
          title: MyText(
            color: white,
            multilanguage: false,
            text: name,
            textalign: TextAlign.left,
            fontsizeNormal: Dimens.textMedium,
            maxline: 1,
            fontwaight: FontWeight.w500,
            overflow: TextOverflow.ellipsis,
            fontstyle: FontStyle.normal,
          ),
          trailing: lp.canAcceptMore
              ? GestureDetector(
                  onTap: invited ? null : () => lp.inviteParticipant(uid),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: invited ? secondGray : colorPrimary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: MyText(
                      color: white,
                      multilanguage: false,
                      text: invited ? 'Invited' : 'Invite',
                      textalign: TextAlign.center,
                      fontsizeNormal: Dimens.textSmall,
                      maxline: 1,
                      fontwaight: FontWeight.w600,
                      overflow: TextOverflow.ellipsis,
                      fontstyle: FontStyle.normal,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        );
      },
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Reusable small widgets
  // ─────────────────────────────────────────────────────────────────────────
  Widget _chip(String text, {Color color = Colors.black54}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  Widget _iconButton({
    IconData? icon,
    Widget? customChild,
    required VoidCallback onTap,
  }) {
    return InkWell(
      splashColor: transparent,
      highlightColor: transparent,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              colorPrimaryDark.withValues(alpha: 0.85),
              colorPrimary.withValues(alpha: 0.85),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: customChild ?? Icon(icon, color: white, size: 20),
      ),
    );
  }

  Widget _userAvatar(String image) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(50),
      child: image.isNotEmpty
          ? MyNetworkImage(
              imagePath: image,
              height: 40,
              width: 40,
              fit: BoxFit.cover,
            )
          : Container(
              height: 40,
              width: 40,
              color: secondGray,
              child: const Icon(Icons.person, color: Colors.white54, size: 22),
            ),
    );
  }

  Widget _sheetHandle() {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _emptyTabHint(String msg) {
    return Center(
      child: MyText(
        color: gray,
        multilanguage: false,
        text: msg,
        textalign: TextAlign.center,
        fontsizeNormal: Dimens.textMedium,
        maxline: 2,
        fontwaight: FontWeight.w400,
        overflow: TextOverflow.ellipsis,
        fontstyle: FontStyle.normal,
      ),
    );
  }
}

class _FlyingHeart extends StatefulWidget {
  final Offset startPosition;
  final VoidCallback onComplete;
  const _FlyingHeart({required this.startPosition, required this.onComplete});

  @override
  State<_FlyingHeart> createState() => _FlyingHeartState();
}

class _FlyingHeartState extends State<_FlyingHeart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _positionAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  bool _animationsReady = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.5).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );
    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
    );
    _controller.addListener(() {
      if (!mounted) return;
      setState(() {});
    });
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_animationsReady) {
      final targetPosition = Offset(
        widget.startPosition.dx,
        MediaQuery.of(context).size.height * 0.3,
      );
      _positionAnimation =
          Tween<Offset>(
            begin: widget.startPosition,
            end: targetPosition,
          ).animate(
            CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
          );
      _animationsReady = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_animationsReady) return const SizedBox.shrink();
    return Positioned(
      left: _positionAnimation.value.dx - 20,
      top: _positionAnimation.value.dy - 20,
      child: IgnorePointer(
        child: Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: const Icon(Icons.favorite, color: Colors.red, size: 100),
          ),
        ),
      ),
    );
  }
}

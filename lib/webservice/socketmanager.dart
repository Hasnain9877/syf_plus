import 'dart:developer';

import '/livestream/multilivestreamprovider.dart';
import '/utils/constant.dart';
import '/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class SocketManager {
  static SocketManager? _instance;
  io.Socket? _socket;

  factory SocketManager() {
    _instance ??= SocketManager._internal();
    return _instance!;
  }

  SocketManager._internal() {
    if (Constant.socketUrl.isEmpty) {
      debugPrint(
        "Socket URL is empty, please set the socket URL in Constant class.",
      );
      return;
    }
    printLog("Socket URL .==== ${Constant.socketUrl}");
    _socket = io.io(Constant.socketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
      'timeout': 5000,
      'forceNew': true,
      'query': {'app': Constant.appPackageName, 'version': Constant.appVersion},
    });
    printLog(
      "Socket URL is ${_socket?.id} ===== second ids ${_socket?.ids} ${_socket?.connected}${_socket?.query}",
    );
    socket?.on('connect', (_) {
      debugPrint('Connected to server');
    });

    socket?.onConnectError((data) {
      debugPrint('Connection Error Socket: $data');
    });

    socket?.onError((data) {
      debugPrint('Error: $data');
    });

    socket?.onDisconnect((_) {
      debugPrint('Disconnected from Socket.io server');
    });
  }

  /* ================================ Emit Methods ================================ */

  Future<void> goLive(dynamic userId, roomId) async {
    socket?.emit('goLive', {"user_id": userId, "room_id": roomId});
    printLog("Go Live test $userId and RoomId $roomId");
  }

  Future<void> addView(dynamic userId, roomId) async {
    socket?.emit('addView', {"user_id": userId, "room_id": roomId});
    printLog("View add test test");
  }

  void endLive(dynamic userId, roomId) {
    socket?.emit('endLive', {"user_id": userId, "room_id": roomId});
  }

  void lessView(dynamic userId, roomId) {
    socket?.emit('lessView', {"user_id": userId, "room_id": roomId});
  }

  void sendGift(dynamic userId, roomId, giftId, targetUserId) {
    socket?.emit('sendGift', {
      "user_id": userId,
      "room_id": roomId,
      "gift_id": giftId,
      "target_user_id": targetUserId,
    });
  }

  void sendComment(dynamic userId, roomId, comment) {
    socket?.emit('liveChat', {
      "user_id": userId,
      "room_id": roomId,
      "comment": comment,
    });
  }

  /* ================================ Emit Methods (Send Data in Socket) ================================ */

  void roomDelete(dynamic roomId, callAction) {
    socket?.on('roomDeleted', (data) async {
      if (data["room_id"] == roomId) {
        callAction();
      }
    });
  }

  /* ================================ On Methods (Receive SocketData) ================================ */

  /* ================================ Multi-User Live Emit Methods ================================ */

  /// Notify server that a guest joined the stage.
  void participantJoined(dynamic userId, roomId, participantId) {
    socket?.emit('participantJoined', {
      "user_id": userId,
      "room_id": roomId,
      "participant_id": participantId,
    });
  }

  /// Notify server that a guest left the stage.
  void participantLeft(dynamic userId, roomId, participantId) {
    socket?.emit('participantLeft', {
      "user_id": userId,
      "room_id": roomId,
      "participant_id": participantId,
    });
  }

  /// Notify server that host kicked a guest.
  void participantKicked(dynamic userId, roomId, kickedId) {
    socket?.emit('participantKicked', {
      "user_id": userId,
      "room_id": roomId,
      "kicked_id": kickedId,
    });
  }

  /* ================================ Multi-User Live On Methods ================================ */

  Future<void> receiveGiftMulti({
    required MultiLiveStreamProvider provider,
  }) async {
    socket?.on('sendGiftToClient', (data) {
      try {
        if (data == null) {
          debugPrint("❌ Gift data is NULL");
          return;
        }

        if (data is! Map) {
          debugPrint("❌ Invalid gift data type: $data");
          return;
        }

        final image = data["image"]?.toString() ?? "";
        final giftId = data["gift_id"]?.toString() ?? "";
        final targetId = data["target_user_id"]?.toString() ?? "";
        final coins = int.tryParse(data["coins"]?.toString() ?? "0") ?? 0;

        debugPrint("🎁 Gift received: $image");

        provider.sendGift(
          url: image,
          giftId: giftId,
          targetUserId: targetId,
          coins: coins,
        );
      } catch (e) {
        debugPrint("❌ Gift parse error: $e");
      }
      log("Gift received from server for logging: $data");
    });
  }

  Future<void> receiveCommentMulti({
    required MultiLiveStreamProvider provider,
  }) async {
    socket?.on('liveChatToClient', (data) async {
      await provider.sendComment(socketData: data);
    });
  }

  Future<void> totalUserCountMulti({
    required MultiLiveStreamProvider provider,
  }) async {
    socket?.on('addViewCountToClient', (data) {
      // viewerCount is computed; just trigger notify
      provider.safeNotify();
    });
  }

  /* ================================ Multi-User Live On Methods ================================ */

  /* ================================ Real-time Voting Methods ================================ */

  /// Registers a callback for real-time vote updates from various socket events.
  void listenToVoteUpdates(Function(int hostId, int voteCount) onVoteUpdate) {
    final events = [
      'voteUpdate',
      'voteCountUpdated',
      'voteCast',
      'vote_count_updated',
      'vote_count',
    ];
    for (final event in events) {
      socket?.on(event, (data) {
        try {
          if (data != null && data is Map) {
            final hostId = (data['host_id'] as num?)?.toInt();
            final voteCount = (data['vote_count'] as num?)?.toInt();
            if (hostId != null && voteCount != null) {
              onVoteUpdate(hostId, voteCount);
            }
          }
        } catch (e) {
          debugPrint("Error parsing $event socket data: $e");
        }
      });
    }
  }

  /// Removes all listeners for vote update socket events.
  void stopListeningToVoteUpdates() {
    final events = [
      'voteUpdate',
      'voteCountUpdated',
      'voteCast',
      'vote_count_updated',
      'vote_count',
    ];
    for (final event in events) {
      socket?.off(event);
    }
  }

  /// Emits a vote cast event to notify other clients in real-time.
  void emitVoteCast({required int hostId, required int voteCount}) {
    final data = {'host_id': hostId, 'vote_count': voteCount};
    socket?.emit('voteUpdate', data);
    socket?.emit('voteCast', data);
  }

  /* ================================ Real-time Voting Methods ================================ */

  /* ================================ Clear Socket ================================ */

  Future<void> removeListner() async {
    socket?.off("liveChatToClient");
    socket?.off("liveChat");
    socket?.off("addViewCountToClient");
    socket?.off("sendGiftToClient");
  }

  /* ================================ Clear Socket ================================ */

  io.Socket? get socket => _socket;
}

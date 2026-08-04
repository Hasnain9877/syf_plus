import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import '/model/chatmodel/chatmessagemodel.dart';
import '/model/chatmodel/chatrequestmodel.dart';
import '/model/chatmodel/chatusermodel.dart';
import '/model/chatmodel/conversionmodel.dart';
import '/model/chatmodel/lastmessagemodel.dart';
import '/model/successmodel.dart';
import '/utils/firebaseconstant.dart';
import '/utils/utils.dart';
import '/webservice/apiservice.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

class ChatProvider extends ChangeNotifier {
  int? indexValue = 1;

  void setIndex(int index) {
    indexValue = index;
    notifyListeners();
  }

  /* Video and image uplaod show progress bar  */
  Map<String, bool> videoUploading = {};

  void setVideoUploading(String tempId, bool value) {
    videoUploading[tempId] = value;
    notifyListeners();
  }

  bool isVideoUploading(String tempId) => videoUploading[tempId] ?? false;
  /* Firebase message  */
  final FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  final FirebaseStorage firebaseStorage = FirebaseStorage.instance;
  List<QueryDocumentSnapshot> listMessage = [];

  bool isLoadingMore = false;
  bool hasMoreMessages = true;
  int _messageLimit = 50;
  static const int _messagePageSize = 20;
  String _cachedGroupChatId = "";
  StreamSubscription<QuerySnapshot>? _chatSub;

  // In-memory cache so repeated stream updates don't re-fetch unchanged user profiles
  final Map<String, ChatUserModel> _userCache = {};

  String getConversationId(String uid1, String uid2) {
    return uid1.compareTo(uid2) > 0 ? '$uid1-$uid2' : '$uid2-$uid1';
  }

  // 🔥 Stream function to load all users of chat
  Stream<List<ConversionModel>> getConversationStream(String currentUserId) {
    return FirebaseFirestore.instance
        .collection(FirestoreConstants.pathMessageCollection)
        .where("users", arrayContains: currentUserId)
        .snapshots()
        .asyncMap((query) async {
          // Fetch all user profiles in parallel instead of sequentially
          final futures = query.docs.map((doc) async {
            final data = doc.data() as Map<String, dynamic>? ?? {};

            final users = data["users"] as List? ?? [];
            final otherId = users.firstWhere(
              (u) => u.toString() != currentUserId,
              orElse: () => "",
            );

            if (otherId == "") return null;

            // Return cached profile to avoid redundant Firestore reads
            ChatUserModel? chatUser = _userCache[otherId];
            if (chatUser == null) {
              // Try Firestore local disk cache first (instant) before hitting network
              DocumentSnapshot userSnap;
              try {
                userSnap = await FirebaseFirestore.instance
                    .collection(FirestoreConstants.pathUserCollection)
                    .doc(otherId)
                    .get(const GetOptions(source: Source.cache));
              } catch (_) {
                // Cache miss – fall back to server
                userSnap = await FirebaseFirestore.instance
                    .collection(FirestoreConstants.pathUserCollection)
                    .doc(otherId)
                    .get();
              }

              if (!userSnap.exists) return null;

              chatUser = ChatUserModel.fromMap(
                userSnap.data() as Map<String, dynamic>,
              );
              _userCache[otherId] = chatUser;
            }

            final lastMsgMap =
                data["lastMessage"] as Map<String, dynamic>? ?? {};

            return ConversionModel()
              ..chatUserModel = chatUser
              ..lastMessage = LastMessage.fromMap(lastMsgMap);
          });

          final list = (await Future.wait(
            futures,
          )).whereType<ConversionModel>().toList();

          list.sort((a, b) {
            int aTs = int.tryParse(a.lastMessage?.timestamp ?? "0") ?? 0;
            int bTs = int.tryParse(b.lastMessage?.timestamp ?? "0") ?? 0;
            return bTs.compareTo(aTs);
          });

          return list;
        });
  }

  /* user chat load  */

  // ✅ Start listening to chat messages (initial limit 50, paginate +20 on scroll)
  Future<void> listenToChatMessages(
    String currentUserId,
    String toChatId,
  ) async {
    if (currentUserId.isEmpty || toChatId.isEmpty) return;

    _cachedGroupChatId = getConversationId(currentUserId, toChatId);
    _chatSub?.cancel();

    _chatSub = firebaseFirestore
        .collection(FirestoreConstants.pathMessageCollection)
        .doc(_cachedGroupChatId)
        .collection(_cachedGroupChatId)
        .orderBy("timestamp", descending: true)
        .limit(_messageLimit)
        .snapshots()
        .listen((snapshot) {
          listMessage = snapshot.docs;
          // If returned count is less than the limit, no older messages exist
          hasMoreMessages = snapshot.docs.length >= _messageLimit;
          isLoadingMore = false;
          notifyListeners();
        });
  }

  /// Load 20 more older messages by increasing the Firestore limit and resubscribing.
  Future<void> loadMoreMessages() async {
    if (isLoadingMore || !hasMoreMessages || _cachedGroupChatId.isEmpty) return;
    isLoadingMore = true;
    notifyListeners();
    _messageLimit += _messagePageSize;
    _chatSub?.cancel();
    _chatSub = firebaseFirestore
        .collection(FirestoreConstants.pathMessageCollection)
        .doc(_cachedGroupChatId)
        .collection(_cachedGroupChatId)
        .orderBy("timestamp", descending: true)
        .limit(_messageLimit)
        .snapshots()
        .listen((snapshot) {
          listMessage = snapshot.docs;
          hasMoreMessages = snapshot.docs.length >= _messageLimit;
          isLoadingMore = false;
          notifyListeners();
        });
  }

  /* USer List */
  Future<List<ConversionModel>> getConversation(String currentUserId) async {
    final query = await FirebaseFirestore.instance
        .collection(FirestoreConstants.pathMessageCollection)
        .where("users", arrayContains: currentUserId)
        .get();

    final futures = query.docs.map((doc) async {
      final data = doc.data() as Map<String, dynamic>? ?? {};

      final users = data["users"] as List? ?? [];
      final otherId = users.firstWhere(
        (u) => u.toString() != currentUserId,
        orElse: () => "",
      );

      if (otherId.isEmpty) return null;

      final userSnap = await FirebaseFirestore.instance
          .collection(FirestoreConstants.pathUserCollection)
          .doc(otherId)
          .get();

      if (!userSnap.exists) return null;

      final chatUser = ChatUserModel.fromMap(
        userSnap.data() as Map<String, dynamic>,
      );

      final lastMessage = LastMessage.fromMap(data["lastMessage"] ?? {});

      return ConversionModel()
        ..chatUserModel = chatUser
        ..lastMessage = lastMessage;
    });

    final tempList = (await Future.wait(
      futures,
    )).whereType<ConversionModel>().toList();

    /// ✅ REMOVE DUPLICATES (by user id)
    final Map<String, ConversionModel> uniqueMap = {};

    for (final item in tempList) {
      final userId = item.chatUserModel?.id?.toString();
      if (userId != null) {
        uniqueMap[userId] = item;
      }
    }

    final list = uniqueMap.values.toList();

    /// sort by last message timestamp DESC
    list.sort((a, b) {
      final aTs = int.tryParse(a.lastMessage?.timestamp.toString() ?? "0") ?? 0;
      final bTs = int.tryParse(b.lastMessage?.timestamp.toString() ?? "0") ?? 0;
      return bTs.compareTo(aTs);
    });

    return list;
  }

  /* ----- addFieldsInFirestore (create or update chatroom doc with lastMessage) ----- */
  Future<void> addFieldsInFirestore(
    String collectionPath,
    String convId,
    String myFireId,
    String toFireId,
  ) async {
    final docRef = firebaseFirestore.collection(collectionPath).doc(convId);

    final docSnapshot = await docRef.get();
    if (docSnapshot.exists &&
        (docSnapshot.data() ?? {}).containsKey("lastMessage")) {
      // update users/users array only
      await docRef
          .update({
            "convId": convId,
            "users": [myFireId, toFireId],
          })
          .catchError((e, st) {
            printLog("addFieldInFirestore update error ===> $e");
          });
    } else {
      // create with lastMessage empty
      await docRef
          .set({
            "convId": convId,
            "users": [myFireId, toFireId],
            "lastMessage": {
              "content": "",
              "idFrom": myFireId,
              "idTo": toFireId,
              "read": false,
              "timestamp": DateTime.now().millisecondsSinceEpoch.toString(),
              "type": 0,
              "name": "",
              "profileurl": "",
            },
          })
          .catchError((e, st) {
            printLog("addFieldInFirestore set error ===> $e");
          });
    }
  }

  Future<void> updateDataFirestore(
    String collectionPath,
    String docPath,
    Map<String, dynamic> dataNeedUpdate,
  ) async {
    printLog("collectionPath ===> $collectionPath");
    printLog("docPath ===> $docPath");
    firebaseFirestore
        .collection(collectionPath)
        .doc(docPath)
        .update(dataNeedUpdate)
        .onError((error, stackTrace) {
          printLog("updateDataFirestore error ===> ${error.toString()}");
          printLog(
            "updateDataFirestore stackTrace ===> ${stackTrace.toString()}",
          );
        });
  }

  /* Request list show the */
  Stream<List<ChatRequestModel>> getChatRequestStream(String currentUserId) {
    return firebaseFirestore
        .collection(FirestoreConstants.pathChatRequestCollection)
        .where("receiverId", isEqualTo: currentUserId)
        .where("status", isEqualTo: 0) // pending
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ChatRequestModel.fromDocument(doc))
              .toList();
        });
  }

  // Cache for getChatRequestBetween streams to avoid recreating on every rebuild
  final Map<String, Stream<ChatRequestModel?>> _chatRequestStreams = {};

  // Realtime stream of request between 2 users
  Stream<ChatRequestModel?> getChatRequestBetween(
    String userAId,
    String userBId,
  ) {
    final requestId = getConversationId(userAId, userBId);

    if (_chatRequestStreams.containsKey(requestId)) {
      return _chatRequestStreams[requestId]!;
    }

    printLog("My User Ele Call Time true");
    printLog("My userAId $userAId");
    printLog("My userBId $userBId");
    printLog("My requestId $requestId");

    final stream = firebaseFirestore
        .collection(FirestoreConstants.pathChatRequestCollection)
        .doc(requestId)
        .snapshots()
        .map((doc) => doc.exists ? ChatRequestModel.fromDocument(doc) : null);

    _chatRequestStreams[requestId] = stream;
    return stream;
  }

  Future<void> updateChatRequestStatus({
    required String fromUserId,
    required String toUserId,
    required String status, // use 2 or 3 (accepted/rejected)
  }) async {
    final sortedIds = [fromUserId, toUserId]..sort();
    String requestId = '${sortedIds[1]}-${sortedIds[0]}';

    await firebaseFirestore
        .collection(FirestoreConstants.pathChatRequestCollection)
        .doc(requestId)
        .update({
          "status": status,
          "timestamp": DateTime.now().millisecondsSinceEpoch.toString(),
        });
  }

  Future<void> sendChatRequest({
    required String fromUserId,
    required String toUserId,
    required String username,
    required String useremail,
    required String userimage,
    required String name,
  }) async {
    final sortedIds = [fromUserId, toUserId]..sort();
    String requestId = '${sortedIds[1]}-${sortedIds[0]}';

    await firebaseFirestore
        .collection(FirestoreConstants.pathChatRequestCollection)
        .doc(requestId)
        .set({
          "senderId": fromUserId,
          "receiverId": toUserId,
          "status": 0,
          "timestamp": DateTime.now().millisecondsSinceEpoch.toString(),
          "username": username,
          "email": useremail,
          "profileurl": userimage,
          "name": name,
        });
  }

  /* END the Request code */
  Future<void> sendMessage(
    String content,
    int type,
    String convoID,
    String currentUserId,
    String toUserId, {
    String? videoThum,
    Map<String, dynamic>? storyReply,
  }) async {
    final DocumentReference convoDoc = firebaseFirestore
        .collection(FirestoreConstants.pathMessageCollection)
        .doc(convoID);
    final String nowIso = DateTime.now().millisecondsSinceEpoch.toString();

    final DocumentReference messageDoc = convoDoc
        .collection(convoID)
        .doc(nowIso);

    // message map matches ChatMessageModel.toJson keys
    final messageMap = {
      "messageId": messageDoc.id.toString(),
      "convId": convoID,
      "idFrom": currentUserId,
      "idTo": toUserId,
      "timestamp": nowIso,
      "content": content,
      "videoThum": videoThum,
      "read": false,
      "type": type,
      "requestStatus": 0,
      "storyReply": ?storyReply,
    };

    // 1) set message doc
    await messageDoc.set(messageMap);

    // 2) update lastMessage on convo doc (merge)
    final lastMessageMap = {
      "messageId": messageDoc.id.toString(),
      "convId": convoID,
      "idFrom": currentUserId,
      "idTo": toUserId,
      "timestamp": nowIso,
      "content": content,
      "videoThum": videoThum,
      "read": false,
      "type": type,
      "name": "", // optional; you can fill with sender name
      "profileurl": "", // optional; sender profile
    };

    await convoDoc.set({
      "lastMessage": lastMessageMap,
      "users": [currentUserId, toUserId],
    }, SetOptions(merge: true));
  }

  /* Multiple user send message */

  Future<void> sendMessageToMultipleUsers({
    required String content,
    required int type,
    required String currentUserId,
    required List<String> toUserIds,
    String? videoThum,
  }) async {
    for (final toUserId in toUserIds) {
      final convoID = getConversationId(currentUserId, toUserId);

      await sendMessage(
        content,
        type,
        convoID,
        currentUserId,
        toUserId,
        videoThum: videoThum,
      );
    }
  }

  /* ===================== END ========================= */

  Future updateMessageRead(DocumentSnapshot? document, String convoID) async {
    printLog("updateMessageRead documentId ===> ${document?.id ?? ""}");
    if (document == null) return;
    final messageRef = firebaseFirestore
        .collection(FirestoreConstants.pathMessageCollection)
        .doc(convoID)
        .collection(convoID)
        .doc(document.id);

    await messageRef.update(<String, dynamic>{"read": true});
  }

  Future<void> updateLastMessageStatus(String convoID) async {
    printLog("convoID ===> $convoID");
    String timestamp = DateTime.now().millisecondsSinceEpoch.toString();

    final convoRef = firebaseFirestore
        .collection(FirestoreConstants.pathMessageCollection)
        .doc(convoID);

    await convoRef.update({
      "lastMessage.content": "",
      "lastMessage.timestamp": timestamp,
      "lastMessage.read": true,
    });
  }

  /* ----- Check if doc exists and contains a field ----- */
  Future<bool> checkInFirestore(
    String collectionPath,
    String docId,
    String fieldName,
  ) async {
    var doc = await firebaseFirestore
        .collection(collectionPath)
        .doc(docId)
        .get();
    if (doc.exists) {
      if ((doc.data() ?? {}).containsKey(fieldName)) {
        return true;
      }
      return false;
    }
    return false;
  }

  /* New Code */
  Stream<QuerySnapshot> getUserChatStream(
    String currentUserId,
    String toUserId,
  ) {
    if (currentUserId.isEmpty || toUserId.isEmpty) {
      return const Stream.empty();
    }

    String groupChatId = (currentUserId.compareTo(toUserId) > 0)
        ? '$currentUserId-$toUserId'
        : '$toUserId-$currentUserId';

    printLog("getUserChatStream groupChatId ===> $groupChatId");

    return firebaseFirestore
        .collection(FirestoreConstants.pathMessageCollection)
        .doc(groupChatId)
        .collection(groupChatId)
        .orderBy(
          "timestamp",
          descending: true,
        ) // fixed: was using timestamp value as field name
        .limit(50)
        .snapshots();
  }

  /* ── Online presence ── */

  /// Stream the online status of any user (uses existing user collection)
  Stream<bool> getUserOnlineStream(String userId) {
    if (userId.isEmpty) return Stream.value(false);
    return firebaseFirestore
        .collection(FirestoreConstants.pathUserCollection)
        .doc(userId)
        .snapshots()
        .map((doc) {
          final data = doc.data() ?? {};
          return data["isOnline"] == true;
        });
  }

  /// Update current user's online status in the user collection
  Future<void> setUserOnlineStatus(String userId, bool isOnline) async {
    if (userId.isEmpty) return;
    await firebaseFirestore
        .collection(FirestoreConstants.pathUserCollection)
        .doc(userId)
        .update({"isOnline": isOnline})
        .catchError((e) {
          printLog("setUserOnlineStatus error: $e");
        });
  }

  /* ── Typing indicator ── */

  /// Stream whether [otherUserId] is currently typing in a conversation
  Stream<bool> getTypingStream(String groupChatId, String otherUserId) {
    if (groupChatId.isEmpty || otherUserId.isEmpty) return Stream.value(false);
    return firebaseFirestore
        .collection(FirestoreConstants.pathMessageCollection)
        .doc(groupChatId)
        .snapshots()
        .map((doc) {
          final data = doc.data() ?? {};
          final typingUsers =
              data["typingUsers"] as Map<String, dynamic>? ?? {};
          return typingUsers[otherUserId] == true;
        });
  }

  /// Update typing status in the conversation document (no new collection needed)
  Future<void> setTypingStatus(
    String groupChatId,
    String userId,
    bool isTyping,
  ) async {
    if (groupChatId.isEmpty || userId.isEmpty) return;
    await firebaseFirestore
        .collection(FirestoreConstants.pathMessageCollection)
        .doc(groupChatId)
        .set({
          "typingUsers": {userId: isTyping},
        }, SetOptions(merge: true))
        .catchError((e) {
          printLog("setTypingStatus error: $e");
        });
  }

  /* Delete one message  */
  Future<void> deleteMessageWithFile(ChatMessageModel message, convoId) async {
    printLog("Invalid chatId or messageId $convoId");

    try {
      if ((message.chatId ?? "").isEmpty || (message.messageId ?? "").isEmpty) {
        printLog("Invalid chatId or messageId ${message.messageId}");
        return;
      }

      // delete file from storage if media
      if ((message.content ?? "").isNotEmpty) {
        try {
          if (message.type == TypeMessage.image ||
              message.type == TypeMessage.video ||
              message.type == TypeMessage.sticker) {
            await FirebaseStorage.instance
                .refFromURL(message.content ?? "")
                .delete();
            printLog("Storage file deleted successfully");
          }
        } catch (e) {
          printLog("File delete warning: $e");
        }
      }

      final messageRef = firebaseFirestore
          .collection(FirestoreConstants.pathMessageCollection)
          .doc(convoId)
          .collection(convoId)
          .doc(message.messageId);

      final doc = await messageRef.get();
      if (doc.exists) {
        await messageRef.delete();
        printLog("✅ Message deleted successfully!");
      } else {
        printLog("⚠️ Message not found for deletion");
      }
    } catch (e) {
      printLog("❌ Error deleting message/file: $e");
    }
  }

  /* clear all chat  */
  Future<void> clearGroupChat(BuildContext context, String groupChatId) async {
    Utils.showProgress(context);
    final collectionRef = firebaseFirestore
        .collection(FirestoreConstants.pathMessageCollection)
        .doc(groupChatId)
        .collection(groupChatId);

    try {
      final querySnapshot = await collectionRef.get();

      for (final doc in querySnapshot.docs) {
        final data = doc.data();

        // if media type then try delete file
        final int type = data["type"] is int
            ? data["type"]
            : int.tryParse(data["type"]?.toString() ?? "0") ?? 0;

        if ((type == TypeMessage.image ||
                type == TypeMessage.video ||
                type == TypeMessage.sticker) &&
            (data["content"]?.toString().isNotEmpty ?? false)) {
          try {
            await FirebaseStorage.instance.refFromURL(data["content"]).delete();
          } catch (e) {
            printLog("File delete warning: $e");
          }
        }

        await doc.reference.delete();
      }

      printLog("All messages inside $groupChatId cleared successfully!");
    } catch (e) {
      printLog("Error clearing group chat messages: $e");
    } finally {
      if (!context.mounted) {
        // ignore: use_build_context_synchronously
        Utils().hideProgress(context);
      }
    }
  }

  void providerNoti() {
    notifyListeners();
  }
  /* END */

  /* ===================== Selected Data show ===================== */
  List<ShareContentModel> selectedList = [];

  /// Comma-separated IDs for API
  String get selectedIdString => selectedList.map((e) => e.id).join(',');
  String get selectedFIREString =>
      selectedList.map((e) => e.firebaseId).join(',');

  /// Check if selected
  bool isSelected(String id) {
    return selectedList.any((e) => e.id == id);
  }

  /// Toggle select / unselect
  void toggleSelect({String? id, url, firId}) {
    final index = selectedList.indexWhere((e) => e.id == id);

    if (index != -1) {
      /// ❌ Unselect → remove
      selectedList.removeAt(index);
    } else {
      /// ✅ Select → add
      selectedList.add(
        ShareContentModel(id: id, contentUrl: url, firebaseId: firId),
      );
    }

    notifyListeners();
  }

  void removeData(int index) {
    selectedList.removeAt(index);
    notifyListeners();
  }

  SuccessModel contentShareModel = SuccessModel();

  Future<void> getShareContent(
    String toUserId,
    contentType,
    contentId,
    position,
    dataList,
  ) async {
    contentShareModel = await ApiService().shareContentResponse(
      toUserId,
      contentType,
      contentId,
    );
  }
  /* ===================== Selected Data show END ===================== */

  void clearProvider() {
    indexValue = 1;
    // _userCache is intentionally NOT cleared here so re-opening the chat
    // tab serves user profiles from memory rather than re-fetching from Firestore.
  }

  void clearMessage() {
    videoUploading = {};
    _chatSub?.cancel();
    listMessage = [];
    listMessage.clear();
    isLoadingMore = false;
    hasMoreMessages = true;
    _messageLimit = 50;
    _cachedGroupChatId = "";
  }

  void clearProviderShare() {
    selectedList = [];
    selectedList.clear();
    contentShareModel = SuccessModel();
    notifyListeners();
  }
}

class TypeMessage {
  static const text = 0;
  static const image = 1;
  static const sticker = 2;
  static const video = 3;
}

class ShareContentModel {
  final String? id;
  final String? contentType;
  final String? firebaseId;
  final String? contentUrl;
  final String? userImage;
  final String? userName;

  ShareContentModel({
    this.id,
    this.contentType,
    this.firebaseId,
    this.contentUrl,
    this.userImage,
    this.userName,
  });
}

import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessageModel {
  String? messageId;
  String? chatId;
  String? idFrom;
  String? idTo;
  String? timestamp;
  String? content;
  dynamic videoThum;
  bool? read;
  int? type;
  int? requestStatus; // 0 = pending, 1 = requested, 2 = approved
  Map<String, dynamic>? storyReply;

  ChatMessageModel({
    this.messageId,
    this.chatId,
    this.idFrom,
    this.idTo,
    this.timestamp,
    this.content,
    this.videoThum,
    this.read,
    this.type,
    this.requestStatus,
    this.storyReply,
  });

  /// Convert model -> Firestore JSON
  Map<String, dynamic> toJson() {
    return {
      "messageId": messageId,
      "convId": chatId,
      "idFrom": idFrom,
      "idTo": idTo,
      "timestamp": timestamp,
      "content": content,
      "videoThum": videoThum,
      "read": read,
      "type": type,
      "requestStatus": requestStatus,
      if (storyReply != null) 'storyReply': storyReply,
    };
  }

  /// Convert Firestore Doc -> Model
  factory ChatMessageModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return ChatMessageModel(
      messageId: doc.id,
      chatId: data["convId"] ?? "",
      idFrom: data["idFrom"] ?? "",
      idTo: data["idTo"] ?? "",
      timestamp: data["timestamp"] ?? "",
      content: data["content"] ?? "",
      videoThum: data["videoThum"],
      read: data["read"] ?? false,
      type: data["type"] ?? 0,
      requestStatus: data["requestStatus"] ?? 0,
      storyReply: data['storyReply'] as Map<String, dynamic>?,
    );
  }
}

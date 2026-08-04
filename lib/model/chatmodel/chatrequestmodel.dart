import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRequestModel {
  final String? senderId;
  final String? receiverId;
  final int? status;
  final String? name;
  final String? username;
  final String? useremail;
  final String? userimage;
  final String? requestId; // document ID
  final String? timestamp;

  ChatRequestModel({
    this.senderId,
    this.receiverId,
    this.status,
    this.name,
    this.username,
    this.useremail,
    this.userimage,
    this.requestId,
    this.timestamp,
  });

  factory ChatRequestModel.fromDocument(DocumentSnapshot doc) {
    final data = (doc.data() ?? {}) as Map<String, dynamic>;

    /// Parse status safely (int or string supported)
    final rawStatus = data["status"];
    final parsedStatus = rawStatus is int
        ? rawStatus
        : int.tryParse(rawStatus?.toString() ?? "") ?? 0; // default pending = 0

    return ChatRequestModel(
      senderId: data["senderId"]?.toString() ?? "",
      receiverId: data["receiverId"]?.toString() ?? "",
      status: parsedStatus,
      name: data["name"]?.toString() ?? "",
      username: data["username"]?.toString() ?? "",
      useremail: data["email"]?.toString() ?? "",
      userimage: data["profileurl"]?.toString() ?? "",
      requestId: doc.id,
      timestamp: data["timestamp"] ?? "",
    );
  }

  /// Optional: Convert model → JSON
  Map<String, dynamic> toJson() {
    return {
      "senderId": senderId,
      "receiverId": receiverId,
      "status": status,
      "name": name,
      "username": username,
      "email": useremail,
      "profileurl": userimage,
      "timestamp": timestamp,
    };
  }
}

// To parse this JSON data, do
//
//     final getNotificationModel = getNotificationModelFromJson(jsonString);

import 'dart:convert';

GetNotificationModel getNotificationModelFromJson(String str) =>
    GetNotificationModel.fromJson(json.decode(str));

String getNotificationModelToJson(GetNotificationModel data) =>
    json.encode(data.toJson());

class GetNotificationModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  GetNotificationModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory GetNotificationModel.fromJson(Map<String, dynamic> json) =>
      GetNotificationModel(
        status: json["status"],
        message: json["message"],
        result: json["result"] == null
            ? []
            : List<Result>.from(json["result"]!.map((x) => Result.fromJson(x))),
        totalRows: json["total_rows"],
        totalPage: json["total_page"],
        currentPage: json["current_page"],
        morePage: json["more_page"],
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "result": result == null
        ? []
        : List<dynamic>.from(result!.map((x) => x.toJson())),
    "total_rows": totalRows,
    "total_page": totalPage,
    "current_page": currentPage,
    "more_page": morePage,
  };
}

class Result {
  int? id;
  String? type;
  int? userId;
  int? fromUserId;
  int? contentId;
  String? title;
  String? message;
  String? image;
  int? status;
  String? createdAt;
  String? updatedAt;
  String? userName;
  String? userImage;
  int? invitationId;
  String? contentType;
  String? collaborationStatus;
  int? commentId;
  String? roomId;

  Result({
    this.id,
    this.type,
    this.userId,
    this.fromUserId,
    this.contentId,
    this.title,
    this.message,
    this.image,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.userName,
    this.userImage,
    this.invitationId,
    this.contentType,
    this.collaborationStatus,
    this.commentId,
    this.roomId,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    type: json["type"],
    userId: json["user_id"],
    fromUserId: json["from_user_id"],
    contentId: json["content_id"],
    title: json["title"],
    message: json["message"],
    image: json["image"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    userName: json["user_name"],
    userImage: json["user_image"],
    invitationId: json["invitation_id"],
    contentType: json["content_type"],
    collaborationStatus: json["collaboration_status"] ?? json["invite_status"],
    commentId: int.tryParse(json["comment_id"]?.toString() ?? ""),
    roomId: json["room_id"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "type": type,
    "user_id": userId,
    "from_user_id": fromUserId,
    "content_id": contentId,
    "title": title,
    "message": message,
    "image": image,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "user_name": userName,
    "user_image": userImage,
    "invitation_id": invitationId,
    "content_type": contentType,
    "collaboration_status": collaborationStatus,
    "comment_id": commentId,
    "room_id": roomId,
  };
}

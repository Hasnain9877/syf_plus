// To parse this JSON data, do
//
//     final addCommentModel = addCommentModelFromJson(jsonString);

import 'dart:convert';

AddCommentModel addCommentModelFromJson(String str) =>
    AddCommentModel.fromJson(json.decode(str));

String addCommentModelToJson(AddCommentModel data) =>
    json.encode(data.toJson());

class AddCommentModel {
  int? status;
  String? message;
  List<Result>? result;

  AddCommentModel({this.status, this.message, this.result});

  factory AddCommentModel.fromJson(Map<String, dynamic> json) =>
      AddCommentModel(
        status: json["status"],
        message: json["message"],
        result: json["result"] == null
            ? []
            : List<Result>.from(json["result"]!.map((x) => Result.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "result": result == null
        ? []
        : List<dynamic>.from(result!.map((x) => x.toJson())),
  };
}

class Result {
  int? id;
  int? commentId;
  int? userId;
  int? contentType;
  int? contentId;
  String? comment;
  int? status;
  String? createdAt;
  String? updatedAt;
  String? userName;
  String? fullName;
  String? email;
  String? image;
  int? isReply;
  int? totalReply;

  Result({
    this.id,
    this.commentId,
    this.userId,
    this.contentType,
    this.contentId,
    this.comment,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.userName,
    this.fullName,
    this.email,
    this.image,
    this.isReply,
    this.totalReply,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    commentId: json["comment_id"],
    userId: json["user_id"],
    contentType: json["content_type"],
    contentId: json["content_id"],
    comment: json["comment"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    userName: json["user_name"],
    fullName: json["full_name"],
    email: json["email"],
    image: json["image"],
    isReply: json["is_reply"],
    totalReply: json["total_reply"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "comment_id": commentId,
    "user_id": userId,
    "content_type": contentType,
    "content_id": contentId,
    "comment": comment,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "user_name": userName,
    "full_name": fullName,
    "email": email,
    "image": image,
    "is_reply": isReply,
    "total_reply": totalReply,
  };
}

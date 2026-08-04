// To parse this JSON data, do
//
//     final addFeedCommentModel = addFeedCommentModelFromJson(jsonString);

import 'dart:convert';

AddFeedCommentModel addFeedCommentModelFromJson(String str) =>
    AddFeedCommentModel.fromJson(json.decode(str));

String addFeedCommentModelToJson(AddFeedCommentModel data) =>
    json.encode(data.toJson());

class AddFeedCommentModel {
  int? status;
  String? message;
  List<Result>? result;

  AddFeedCommentModel({this.status, this.message, this.result});

  factory AddFeedCommentModel.fromJson(Map<String, dynamic> json) =>
      AddFeedCommentModel(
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
  int? feedId;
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
    this.feedId,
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
    feedId: json["feed_id"],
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
    "feed_id": feedId,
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

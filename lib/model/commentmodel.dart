// To parse this JSON data, do
//
//     final commentModel = commentModelFromJson(jsonString);

import 'dart:convert';

CommentModel commentModelFromJson(String str) =>
    CommentModel.fromJson(json.decode(str));

String commentModelToJson(CommentModel data) => json.encode(data.toJson());

class CommentModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  CommentModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) => CommentModel(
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
  int? isVerfied;
  int? isStory;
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
    this.isVerfied,
    this.isStory,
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
    isVerfied: json["is_verfied"],
    isStory: json["is_story"],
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
    "is_verfied": isVerfied,
    "is_story": isStory,
    "is_reply": isReply,
    "total_reply": totalReply,
  };
}

// To parse this JSON data, do
//
//     final userHighlightContentModel = userHighlightContentModelFromJson(jsonString);

import 'dart:convert';

UserHighlightContentModel userHighlightContentModelFromJson(String str) =>
    UserHighlightContentModel.fromJson(json.decode(str));

String userHighlightContentModelToJson(UserHighlightContentModel data) =>
    json.encode(data.toJson());

class UserHighlightContentModel {
  int? status;
  String? message;
  List<Result>? result;

  UserHighlightContentModel({this.status, this.message, this.result});

  factory UserHighlightContentModel.fromJson(Map<String, dynamic> json) =>
      UserHighlightContentModel(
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
  int? userId;
  String? title;
  String? contentId;
  int? status;
  String? createdAt;
  String? updatedAt;
  List<ContentDatum>? contentData;

  Result({
    this.id,
    this.userId,
    this.title,
    this.contentId,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.contentData,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    userId: json["user_id"],
    title: json["title"],
    contentId: json["content_id"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    contentData: json["content_data"] == null
        ? []
        : List<ContentDatum>.from(
            json["content_data"]!.map((x) => ContentDatum.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "title": title,
    "content_id": contentId,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "content_data": contentData == null
        ? []
        : List<dynamic>.from(contentData!.map((x) => x.toJson())),
  };
}

class ContentDatum {
  int? id;
  int? feedId;
  int? contentType;
  String? image;
  String? video;
  int? status;
  String? createdAt;
  String? updatedAt;

  ContentDatum({
    this.id,
    this.feedId,
    this.contentType,
    this.image,
    this.video,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory ContentDatum.fromJson(Map<String, dynamic> json) => ContentDatum(
    id: json["id"],
    feedId: json["feed_id"],
    contentType: json["content_type"],
    image: json["image"],
    video: json["video"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "feed_id": feedId,
    "content_type": contentType,
    "image": image,
    "video": video,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
  };
}

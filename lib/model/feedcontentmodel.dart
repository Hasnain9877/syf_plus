// To parse this JSON data, do
//
//     final feedContentModel = feedContentModelFromJson(jsonString);

import 'dart:convert';

FeedContentModel feedContentModelFromJson(String str) =>
    FeedContentModel.fromJson(json.decode(str));

String feedContentModelToJson(FeedContentModel data) =>
    json.encode(data.toJson());

class FeedContentModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  FeedContentModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory FeedContentModel.fromJson(Map<String, dynamic> json) =>
      FeedContentModel(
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
  int? feedId;
  int? contentType;
  String? image;
  String? video;
  int? status;
  String? createdAt;
  String? updatedAt;

  Result({
    this.id,
    this.feedId,
    this.contentType,
    this.image,
    this.video,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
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

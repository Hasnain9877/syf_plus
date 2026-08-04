// To parse this JSON data, do
//
//     final userReportModel = userReportModelFromJson(jsonString);

import 'dart:convert';

UserReportModel userReportModelFromJson(String str) =>
    UserReportModel.fromJson(json.decode(str));

String userReportModelToJson(UserReportModel data) =>
    json.encode(data.toJson());

class UserReportModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  UserReportModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory UserReportModel.fromJson(Map<String, dynamic> json) =>
      UserReportModel(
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
  int? userId;
  int? reportUserId;
  int? feedId;
  String? message;
  int? status;
  String? createdAt;
  String? updatedAt;
  String? feedTitle;
  List<FeedContent>? feedContent;
  String? userUserName;
  String? userFullName;
  String? userImage;
  String? reportUserName;
  String? reportUserFullName;
  String? reportUserImage;
  String? reelsTitle;
  String? reelsImage;
  String? reelsContent;

  Result({
    this.id,
    this.userId,
    this.reportUserId,
    this.feedId,
    this.message,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.feedTitle,
    this.feedContent,
    this.userUserName,
    this.userFullName,
    this.userImage,
    this.reportUserName,
    this.reportUserFullName,
    this.reportUserImage,
    this.reelsTitle,
    this.reelsImage,
    this.reelsContent,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    userId: json["user_id"],
    reportUserId: json["report_user_id"],
    feedId: json["feed_id"],
    message: json["message"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    feedTitle: json["feed_title"],
    feedContent: json["feed_content"] == null
        ? []
        : List<FeedContent>.from(
            json["feed_content"]!.map((x) => FeedContent.fromJson(x)),
          ),
    userUserName: json["user_user_name"],
    userFullName: json["user_full_name"],
    userImage: json["user_image"],
    reportUserName: json["report_user_name"],
    reportUserFullName: json["report_user_full_name"],
    reportUserImage: json["report_user_image"],
    reelsTitle: json["reels_title"],
    reelsImage: json["reels_image"],
    reelsContent: json["reels_content"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "report_user_id": reportUserId,
    "feed_id": feedId,
    "message": message,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "feed_title": feedTitle,
    "feed_content": feedContent == null
        ? []
        : List<dynamic>.from(feedContent!.map((x) => x.toJson())),
    "user_user_name": userUserName,
    "user_full_name": userFullName,
    "user_image": userImage,
    "report_user_name": reportUserName,
    "report_user_full_name": reportUserFullName,
    "report_user_image": reportUserImage,
    "reels_title": reelsTitle,
    "reels_image": reelsImage,
    "reels_content": reelsContent,
  };
}

class FeedContent {
  int? id;
  int? feedId;
  int? contentType;
  String? image;
  String? video;
  int? status;
  String? createdAt;
  String? updatedAt;

  FeedContent({
    this.id,
    this.feedId,
    this.contentType,
    this.image,
    this.video,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory FeedContent.fromJson(Map<String, dynamic> json) => FeedContent(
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

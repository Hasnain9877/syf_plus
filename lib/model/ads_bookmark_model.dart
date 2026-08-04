// To parse this JSON data, do
//
//     final adsBookmarkModel = adsBookmarkModelFromJson(jsonString);

import 'dart:convert';

AdsBookmarkModel adsBookmarkModelFromJson(String str) =>
    AdsBookmarkModel.fromJson(json.decode(str));

String adsBookmarkModelToJson(AdsBookmarkModel data) =>
    json.encode(data.toJson());

class AdsBookmarkModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  AdsBookmarkModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory AdsBookmarkModel.fromJson(Map<String, dynamic> json) =>
      AdsBookmarkModel(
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
  int? type;
  String? title;
  int? contentType;
  String? image;
  String? video;
  String? redirectUrl;
  String? mobileNumber;
  int? isLike;
  int? isComment;
  int? isDownload;
  int? totalView;
  int? totalLike;
  int? totalDislike;
  int? totalShare;
  int? watchTime;
  int? status;
  String? createdAt;
  String? updatedAt;
  String? userName;
  String? userImage;
  int? totalComment;
  int? isUserLike;
  int? isFollow;
  int? isBookmark;
  int? isVerified;
  int? isLive;
  int? isStory;
  int? isAd;

  Result({
    this.id,
    this.userId,
    this.type,
    this.title,
    this.contentType,
    this.image,
    this.video,
    this.redirectUrl,
    this.mobileNumber,
    this.isLike,
    this.isComment,
    this.isDownload,
    this.totalView,
    this.totalLike,
    this.totalDislike,
    this.totalShare,
    this.watchTime,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.userName,
    this.userImage,
    this.totalComment,
    this.isUserLike,
    this.isFollow,
    this.isBookmark,
    this.isVerified,
    this.isLive,
    this.isStory,
    this.isAd,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    userId: json["user_id"],
    type: json["type"],
    title: json["title"],
    contentType: json["content_type"],
    image: json["image"],
    video: json["video"],
    redirectUrl: json["redirect_url"],
    mobileNumber: json["mobile_number"],
    isLike: json["is_like"],
    isComment: json["is_comment"],
    isDownload: json["is_download"],
    totalView: json["total_view"],
    totalLike: json["total_like"],
    totalDislike: json["total_dislike"],
    totalShare: json["total_share"],
    watchTime: json["watch_time"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    userName: json["user_name"],
    userImage: json["user_image"],
    totalComment: json["total_comment"],
    isUserLike: json["is_user_like"],
    isFollow: json["is_follow"],
    isBookmark: json["is_bookmark"],
    isVerified: json["is_verified"],
    isLive: json["is_live"],
    isStory: json["is_story"],
    isAd: json["is_ad"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "type": type,
    "title": title,
    "content_type": contentType,
    "image": image,
    "video": video,
    "redirect_url": redirectUrl,
    "mobile_number": mobileNumber,
    "is_like": isLike,
    "is_comment": isComment,
    "is_download": isDownload,
    "total_view": totalView,
    "total_like": totalLike,
    "total_dislike": totalDislike,
    "total_share": totalShare,
    "watch_time": watchTime,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "user_name": userName,
    "user_image": userImage,
    "total_comment": totalComment,
    "is_user_like": isUserLike,
    "is_follow": isFollow,
    "is_bookmark": isBookmark,
    "is_verified": isVerified,
    "is_live": isLive,
    "is_story": isStory,
    "is_ad": isAd,
  };
}

// To parse this JSON data, do
//
//     final userAdsModel = userAdsModelFromJson(jsonString);

import 'dart:convert';

UserAdsModel userAdsModelFromJson(String str) =>
    UserAdsModel.fromJson(json.decode(str));

String userAdsModelToJson(UserAdsModel data) => json.encode(data.toJson());

class UserAdsModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  UserAdsModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory UserAdsModel.fromJson(Map<String, dynamic> json) => UserAdsModel(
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
  int? isVerified;
  String? firebaseId;
  String? userImage;
  int? totalComment;
  int? isUserLike;
  int? isFollow;
  int? isLive;
  int? isStory;
  int? isBookmark;
  int? isAd;
  String? friends;
  int? friendsLike;
  int? othersLike;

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
    this.isVerified,
    this.firebaseId,
    this.userImage,
    this.totalComment,
    this.isUserLike,
    this.isFollow,
    this.isLive,
    this.isStory,
    this.isBookmark,
    this.isAd,
    this.friends,
    this.friendsLike,
    this.othersLike,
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
    isVerified: json["is_verified"],
    firebaseId: json["firebase_id"],
    userImage: json["user_image"],
    totalComment: json["total_comment"],
    isUserLike: json["is_user_like"],
    isFollow: json["is_follow"],
    isLive: json["is_live"],
    isStory: json["is_story"],
    isBookmark: json["is_bookmark"],
    isAd: json["is_ad"],
    friends: json["friends"],
    friendsLike: json["friends_like"],
    othersLike: json["others_like"],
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
    "is_verified": isVerified,
    "firebase_id": firebaseId,
    "user_image": userImage,
    "total_comment": totalComment,
    "is_user_like": isUserLike,
    "is_follow": isFollow,
    "is_live": isLive,
    "is_story": isStory,
    "is_bookmark": isBookmark,
    "is_ad": isAd,
    "friends": friends,
    "friends_like": friendsLike,
    "others_like": othersLike,
  };
}

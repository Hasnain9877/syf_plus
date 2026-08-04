// To parse this JSON data, do
//
//     final feedDetailsModel = feedDetailsModelFromJson(jsonString);

import 'dart:convert';

import 'feedmodel.dart';

FeedDetailsModel feedDetailsModelFromJson(String str) =>
    FeedDetailsModel.fromJson(json.decode(str));

String feedDetailsModelToJson(FeedDetailsModel data) =>
    json.encode(data.toJson());

class FeedDetailsModel {
  int? status;
  String? message;
  List<Result>? result;

  FeedDetailsModel({this.status, this.message, this.result});

  factory FeedDetailsModel.fromJson(Map<String, dynamic> json) =>
      FeedDetailsModel(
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
  String? hashtagId;
  String? description;
  String? latitude;
  String? longitude;
  String? address;
  String? area;
  String? city;
  String? state;
  String? country;
  String? pincode;
  int? isLike;
  int? isComment;
  int? totalLike;
  int? totalShare;
  int? status;
  String? createdAt;
  String? updatedAt;
  String? firebaseId;
  String? userName;
  int? isVerified;
  String? fullName;
  String? email;
  String? countryCode;
  String? mobileNumber;
  String? countryName;
  String? profileImg;
  int? isLive;
  int? isStory;
  String? friends;
  int? friendsLike;
  int? totalComment;
  int? isUserLike;
  int? isFollow;
  int? isBookmark;
  int? isAd;
  int? othrersLike;
  List<FeedContent>? feedContent;
  List<Hasteg>? hastegs;
  int? type;
  String? title;
  int? contentType;
  String? image;
  String? video;
  String? redirectUrl;
  int? isDownload;
  int? totalView;
  int? totalDislike;
  int? watchTime;
  String? userImage;
  int? totalComments;
  int? othersLike;

  Result({
    this.id,
    this.userId,
    this.hashtagId,
    this.description,
    this.latitude,
    this.longitude,
    this.address,
    this.area,
    this.city,
    this.state,
    this.country,
    this.pincode,
    this.isLike,
    this.isComment,
    this.totalLike,
    this.totalShare,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.firebaseId,
    this.userName,
    this.isVerified,
    this.fullName,
    this.email,
    this.countryCode,
    this.mobileNumber,
    this.countryName,
    this.profileImg,
    this.isLive,
    this.isStory,
    this.friends,
    this.friendsLike,
    this.totalComment,
    this.isUserLike,
    this.isFollow,
    this.isBookmark,
    this.isAd,
    this.othrersLike,
    this.feedContent,
    this.hastegs,
    this.type,
    this.title,
    this.contentType,
    this.image,
    this.video,
    this.redirectUrl,
    this.isDownload,
    this.totalView,
    this.totalDislike,
    this.watchTime,
    this.userImage,
    this.totalComments,
    this.othersLike,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    userId: json["user_id"],
    hashtagId: json["hashtag_id"],
    description: json["description"],
    latitude: json["latitude"],
    longitude: json["longitude"],
    address: json["address"],
    area: json["area"],
    city: json["city"],
    state: json["state"],
    country: json["country"],
    pincode: json["pincode"],
    isLike: json["is_like"],
    isComment: json["is_comment"],
    totalLike: json["total_like"],
    totalShare: json["total_share"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    firebaseId: json["firebase_id"],
    userName: json["user_name"],
    isVerified: json["is_verified"],
    fullName: json["full_name"],
    email: json["email"],
    countryCode: json["country_code"],
    mobileNumber: json["mobile_number"],
    countryName: json["country_name"],
    profileImg: json["profile_img"],
    isLive: json["is_live"],
    isStory: json["is_story"],
    friends: json["friends"],
    friendsLike: json["friends_like"],
    totalComment: json["total_comment"],
    isUserLike: json["is_user_like"],
    isFollow: json["is_follow"],
    isBookmark: json["is_bookmark"],
    isAd: json["is_ad"],
    othrersLike: json["othrers_like"],
    feedContent: json["feed_content"] == null
        ? []
        : List<FeedContent>.from(
            json["feed_content"]!.map((x) => FeedContent.fromJson(x)),
          ),
    hastegs: json["hastegs"] == null
        ? []
        : List<Hasteg>.from(json["hastegs"]!.map((x) => Hasteg.fromJson(x))),
    type: json["type"],
    title: json["title"],
    contentType: json["content_type"],
    image: json["image"],
    video: json["video"],
    redirectUrl: json["redirect_url"],
    isDownload: json["is_download"],
    totalView: json["total_view"],
    totalDislike: json["total_dislike"],
    watchTime: json["watch_time"],
    userImage: json["user_image"],
    totalComments: json["total_comments"],
    othersLike: json["others_like"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "hashtag_id": hashtagId,
    "description": description,
    "latitude": latitude,
    "longitude": longitude,
    "address": address,
    "area": area,
    "city": city,
    "state": state,
    "country": country,
    "pincode": pincode,
    "is_like": isLike,
    "is_comment": isComment,
    "total_like": totalLike,
    "total_share": totalShare,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "firebase_id": firebaseId,
    "user_name": userName,
    "is_verified": isVerified,
    "full_name": fullName,
    "email": email,
    "country_code": countryCode,
    "mobile_number": mobileNumber,
    "country_name": countryName,
    "profile_img": profileImg,
    "is_live": isLive,
    "is_story": isStory,
    "friends": friends,
    "friends_like": friendsLike,
    "total_comment": totalComment,
    "is_user_like": isUserLike,
    "is_follow": isFollow,
    "is_bookmark": isBookmark,
    "is_ad": isAd,
    "othrers_like": othrersLike,
    "feed_content": feedContent == null
        ? []
        : List<dynamic>.from(feedContent!.map((x) => x.toJson())),
    "hastegs": hastegs == null
        ? []
        : List<dynamic>.from(hastegs!.map((x) => x.toJson())),
    "type": type,
    "title": title,
    "content_type": contentType,
    "image": image,
    "video": video,
    "redirect_url": redirectUrl,
    "is_download": isDownload,
    "total_view": totalView,
    "total_dislike": totalDislike,
    "watch_time": watchTime,
    "user_image": userImage,
    "total_comments": totalComments,
    "others_like": othersLike,
  };
}

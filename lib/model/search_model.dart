// To parse this JSON data, do
//
//     final searchModel = searchModelFromJson(jsonString);

import 'dart:convert';

import '/model/feedmodel.dart';

SearchModel searchModelFromJson(String str) =>
    SearchModel.fromJson(json.decode(str));

String searchModelToJson(SearchModel data) => json.encode(data.toJson());

class SearchModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  SearchModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory SearchModel.fromJson(Map<String, dynamic> json) => SearchModel(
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
  String? firebaseId;
  int? role;
  int? isVerified;
  String? userName;
  String? fullName;
  String? email;
  String? countryCode;
  String? mobileNumber;
  String? countryName;
  String? description;
  int? type;
  String? image;
  int? deviceType;
  String? deviceToken;
  int? walletBalance;
  int? walletEarning;
  int? isPrivate;
  int? status;
  String? createdAt;
  String? updatedAt;
  int? isLive;
  int? isStory;
  int? userId;
  String? hashtagId;
  String? title;
  String? portraitImg;
  String? content;
  int? musicId;
  int? isComment;
  int? isDownload;
  int? isLike;
  int? totalView;
  int? totalLike;
  int? totalDislike;
  int? totalShare;
  int? watchTime;
  String? latitude;
  String? longitude;
  String? address;
  String? area;
  String? city;
  String? state;
  String? country;
  String? pincode;
  int? isSchedule;
  String? scheduleAt;
  int? isPublish;
  String? userImage;
  int? totalComment;
  int? isUserLike;
  int? isFollow;
  int? isBookmark;
  String? friends;
  int? friendsLike;
  int? othersLike;
  int? isAd;
  String? musicTitle;
  String? musicImage;
  String? musicAudio;
  dynamic musicDuration;
  int? contentType;
  String? video;
  String? redirectUrl;
  int? totalComments;
  String? profileImg;
  List<FeedContent>? feedContent;
  List<Hasteg>? hastegs;
  List<Map<String, dynamic>>? collaborators;
  String? streamUrl;
  String? hlsUrl;
  Map<String, String>? qualityUrls;

  Result({
    this.id,
    this.firebaseId,
    this.role,
    this.isVerified,
    this.userName,
    this.fullName,
    this.email,
    this.countryCode,
    this.mobileNumber,
    this.countryName,
    this.collaborators,
    this.streamUrl,
    this.hlsUrl,
    this.qualityUrls,
    this.description,
    this.type,
    this.image,
    this.deviceType,
    this.deviceToken,
    this.walletBalance,
    this.walletEarning,
    this.isPrivate,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.isLive,
    this.isStory,
    this.userId,
    this.hashtagId,
    this.title,
    this.portraitImg,
    this.content,
    this.musicId,
    this.isComment,
    this.isDownload,
    this.isLike,
    this.totalView,
    this.totalLike,
    this.totalDislike,
    this.totalShare,
    this.watchTime,
    this.latitude,
    this.longitude,
    this.address,
    this.area,
    this.city,
    this.state,
    this.country,
    this.pincode,
    this.isSchedule,
    this.scheduleAt,
    this.isPublish,
    this.userImage,
    this.totalComment,
    this.isUserLike,
    this.isFollow,
    this.isBookmark,
    this.friends,
    this.friendsLike,
    this.othersLike,
    this.isAd,
    this.musicTitle,
    this.musicImage,
    this.musicAudio,
    this.musicDuration,
    this.contentType,
    this.video,
    this.redirectUrl,
    this.totalComments,
    this.profileImg,
    this.feedContent,
    this.hastegs,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    firebaseId: json["firebase_id"],
    role: json["role"],
    isVerified: json["is_verified"],
    userName: json["user_name"],
    fullName: json["full_name"],
    collaborators:
        json["collaborators"] != null && json["collaborators"] is List
        ? (json["collaborators"] as List)
              .map((e) => Map<String, dynamic>.from(e))
              .toList()
        : null,
    streamUrl: json["stream_url"],
    hlsUrl: json["hls_url"],
    qualityUrls: json["quality_urls"] is Map
        ? Map<String, String>.from((json["quality_urls"] as Map).map((k, v) => MapEntry(k.toString(), v.toString())))
        : <String, String>{},
    email: json["email"],
    countryCode: json["country_code"],
    mobileNumber: json["mobile_number"],
    countryName: json["country_name"],
    description: json["description"],
    type: json["type"],
    image: json["image"],
    deviceType: json["device_type"],
    deviceToken: json["device_token"],
    walletBalance: json["wallet_balance"],
    walletEarning: json["wallet_earning"],
    isPrivate: json["is_private"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    isLive: json["is_live"],
    isStory: json["is_story"],
    userId: json["user_id"],
    hashtagId: json["hashtag_id"],
    title: json["title"],
    portraitImg: json["portrait_img"],
    content: json["content"],
    musicId: json["music_id"],
    isComment: json["is_comment"],
    isDownload: json["is_download"],
    isLike: json["is_like"],
    totalView: json["total_view"],
    totalLike: json["total_like"],
    totalDislike: json["total_dislike"],
    totalShare: json["total_share"],
    watchTime: json["watch_time"],
    latitude: json["latitude"],
    longitude: json["longitude"],
    address: json["address"],
    area: json["area"],
    city: json["city"],
    state: json["state"],
    country: json["country"],
    pincode: json["pincode"],
    isSchedule: json["is_schedule"],
    scheduleAt: json["schedule_at"],
    isPublish: json["is_publish"],
    userImage: json["user_image"],
    totalComment: json["total_comment"],
    isUserLike: json["is_user_like"],
    isFollow: json["is_follow"],
    isBookmark: json["is_bookmark"],
    friends: json["friends"],
    friendsLike: json["friends_like"],
    othersLike: json["others_like"],
    isAd: json["is_ad"],
    musicTitle: json["music_title"],
    musicImage: json["music_image"],
    musicAudio: json["music_audio"],
    musicDuration: json["music_duration"],
    contentType: json["content_type"],
    video: json["video"],
    redirectUrl: json["redirect_url"],
    totalComments: json["total_comments"],
    profileImg: json["profile_img"],
    feedContent: json["feed_content"] == null
        ? []
        : List<FeedContent>.from(
            json["feed_content"]!.map((x) => FeedContent.fromJson(x)),
          ),
    hastegs: json["hastegs"] == null
        ? []
        : List<Hasteg>.from(json["hastegs"]!.map((x) => Hasteg.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "firebase_id": firebaseId,
    "role": role,
    "is_verified": isVerified,
    "user_name": userName,
    "full_name": fullName,
    "email": email,
    "collaborators": collaborators ?? [],
    "country_code": countryCode,
    "mobile_number": mobileNumber,
    "country_name": countryName,
    "description": description,
    "type": type,
    "image": image,
    "device_type": deviceType,
    "device_token": deviceToken,
    "wallet_balance": walletBalance,
    "wallet_earning": walletEarning,
    "is_private": isPrivate,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "is_live": isLive,
    "is_story": isStory,
    "user_id": userId,
    "hashtag_id": hashtagId,
    "title": title,
    "portrait_img": portraitImg,
    "content": content,
    "music_id": musicId,
    "is_comment": isComment,
    "is_download": isDownload,
    "is_like": isLike,
    "total_view": totalView,
    "total_like": totalLike,
    "total_dislike": totalDislike,
    "total_share": totalShare,
    "watch_time": watchTime,
    "latitude": latitude,
    "longitude": longitude,
    "address": address,
    "area": area,
    "city": city,
    "state": state,
    "country": country,
    "pincode": pincode,
    "is_schedule": isSchedule,
    "schedule_at": scheduleAt,
    "is_publish": isPublish,
    "user_image": userImage,
    "total_comment": totalComment,
    "is_user_like": isUserLike,
    "is_follow": isFollow,
    "is_bookmark": isBookmark,
    "friends": friends,
    "friends_like": friendsLike,
    "others_like": othersLike,
    "is_ad": isAd,
    "music_title": musicTitle,
    "music_image": musicImage,
    "music_audio": musicAudio,
    "music_duration": musicDuration,
    "content_type": contentType,
    "video": video,
    "redirect_url": redirectUrl,
    "total_comments": totalComments,
    "profile_img": profileImg,
    "feed_content": feedContent == null
        ? []
        : List<dynamic>.from(feedContent!.map((x) => x.toJson())),
    "hastegs": hastegs == null
        ? []
        : List<dynamic>.from(hastegs!.map((x) => x.toJson())),
  };
}

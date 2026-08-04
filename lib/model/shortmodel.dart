// To parse this JSON data, do
//
//     final shortModel = shortModelFromJson(jsonString);

import 'dart:convert';

ShortModel shortModelFromJson(String str) =>
    ShortModel.fromJson(json.decode(str));

String shortModelToJson(ShortModel data) => json.encode(data.toJson());

class ShortModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  ShortModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory ShortModel.fromJson(Map<String, dynamic> json) => ShortModel(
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
  String? hashtagId;
  String? title;
  String? portraitImg;
  String? content;
  int? musicId;
  int? isComment;
  int? isDownload;
  int? isLike;
  int? isSubscription;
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
  int? isBookmark;
  int? isLive;
  int? isStory;
  String? friends;
  int? friendsLike;
  int? othersLike;
  int? isAd;
  String? musicTitle;
  String? musicImage;
  String? musicAudio;
  dynamic musicDuration;
  int? type;
  int? contentType;
  String? image;
  String? video;
  String? redirectUrl;
  String? mobileNumber;
  int? totalComments;
  List<Map<String, dynamic>>? collaborators;
  int? isRepost;
  int? isUserRepost;
  int? totalRepost;
  int? originalContentId;
  int? originalUserId;
  String? originalUserName;
  String? repostedByName;
  String? streamUrl;
  String? hlsUrl;
  String? thumbnailUrl;
  Map<String, String>? qualityUrls;


  Result({
    this.id,
    this.userId,
    this.hashtagId,
    this.title,
    this.portraitImg,
    this.content,
    this.musicId,
    this.isComment,
    this.collaborators,
    this.isRepost,
    this.isUserRepost,
    this.totalRepost,
    this.originalContentId,
    this.originalUserId,
    this.originalUserName,
    this.repostedByName,
    this.streamUrl,
    this.hlsUrl,
    this.thumbnailUrl,
    this.qualityUrls,
    this.isDownload,
    this.isLike,
    this.isSubscription,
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
    this.isBookmark,
    this.isLive,
    this.isStory,
    this.friends,
    this.friendsLike,
    this.othersLike,
    this.isAd,
    this.musicTitle,
    this.musicImage,
    this.musicAudio,
    this.musicDuration,
    this.type,
    this.contentType,
    this.image,
    this.video,
    this.redirectUrl,
    this.mobileNumber,
    this.totalComments,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    isRepost: json["is_repost"] ?? 0,
    isUserRepost: json["is_user_repost"] ?? 0,
    totalRepost: json["total_repost"] ?? 0,
    originalContentId: json["original_content_id"],
    originalUserId: json["original_user_id"],
    originalUserName: json["original_user_name"],
    repostedByName: json["reposted_by_name"],
    streamUrl: json["stream_url"],
    hlsUrl: json["hls_url"],
    thumbnailUrl: json["thumbnail_url"],
    qualityUrls: json["quality_urls"] is Map
        ? Map<String, String>.from((json["quality_urls"] as Map).map((k, v) => MapEntry(k.toString(), v.toString())))
        : <String, String>{},
    id: json["id"],
    userId: json["user_id"],
    hashtagId: json["hashtag_id"],
    title: json["title"],
    portraitImg: json["portrait_img"],
    content: json["content"],
    musicId: json["music_id"],
    isComment: json["is_comment"],
    isDownload: json["is_download"],
    isLike: json["is_like"],
    isSubscription: json["is_subscription"],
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
    isBookmark: json["is_bookmark"],
    isLive: json["is_live"],
    isStory: json["is_story"],
    friends: json["friends"],
    friendsLike: json["friends_like"],
    othersLike: json["others_like"],
    isAd: json["is_ad"],
    musicTitle: json["music_title"],
    musicImage: json["music_image"],
    musicAudio: json["music_audio"],
    musicDuration: json["music_duration"],
    type: json["type"],
    contentType: json["content_type"],
    image: json["image"],
    video: json["video"],
    redirectUrl: json["redirect_url"],
    mobileNumber: json["mobile_number"],
    totalComments: json["total_comments"],
    collaborators:
        json["collaborators"] != null && json["collaborators"] is List
        ? (json["collaborators"] as List)
              .map((e) => Map<String, dynamic>.from(e))
              .toList()
        : null,
  );

  Map<String, dynamic> toJson() => {
    "collaborators": collaborators ?? [],
    "is_repost": isRepost,
    "is_user_repost": isUserRepost,
    "total_repost": totalRepost,
    "original_content_id": originalContentId,
    "original_user_id": originalUserId,
    "original_user_name": originalUserName,
    "reposted_by_name": repostedByName,
    "stream_url": streamUrl,
    "hls_url": hlsUrl,
    "thumbnail_url": thumbnailUrl,
    "quality_urls": qualityUrls ?? <String, String>{},
    "id": id,
    "user_id": userId,
    "hashtag_id": hashtagId,
    "title": title,
    "portrait_img": portraitImg,
    "content": content,
    "music_id": musicId,
    "is_comment": isComment,
    "is_download": isDownload,
    "is_like": isLike,
    "is_subscription": isSubscription,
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
    "is_bookmark": isBookmark,
    "is_live": isLive,
    "is_story": isStory,
    "friends": friends,
    "friends_like": friendsLike,
    "others_like": othersLike,
    "is_ad": isAd,
    "music_title": musicTitle,
    "music_image": musicImage,
    "music_audio": musicAudio,
    "music_duration": musicDuration,
    "type": type,
    "content_type": contentType,
    "image": image,
    "video": video,
    "redirect_url": redirectUrl,
    "mobile_number": mobileNumber,
    "total_comments": totalComments,
  };
}

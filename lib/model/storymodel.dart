// To parse this JSON data, do
//
//     final storyModel = storyModelFromJson(jsonString);

import 'dart:convert';

StoryModel storyModelFromJson(String str) =>
    StoryModel.fromJson(json.decode(str));

String storyModelToJson(StoryModel data) => json.encode(data.toJson());

class StoryModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  StoryModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) => StoryModel(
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
  int? contentType;
  int? isBuy;
  List<LiveUserDatum>? liveUserData;
  List<Story>? story;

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
    this.contentType,
    this.isBuy,
    this.liveUserData,
    this.story,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    firebaseId: json["firebase_id"],
    role: json["role"],
    isVerified: json["is_verified"],
    userName: json["user_name"],
    fullName: json["full_name"],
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
    contentType: json["content_type"],
    isBuy: json["is_buy"],
    liveUserData: json["live_user_data"] == null
        ? []
        : List<LiveUserDatum>.from(
            json["live_user_data"]!.map((x) => LiveUserDatum.fromJson(x)),
          ),
    story: json["story"] == null
        ? []
        : List<Story>.from(json["story"]!.map((x) => Story.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "firebase_id": firebaseId,
    "role": role,
    "is_verified": isVerified,
    "user_name": userName,
    "full_name": fullName,
    "email": email,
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
    "content_type": contentType,
    "is_buy": isBuy,
    "live_user_data": liveUserData == null
        ? []
        : List<dynamic>.from(liveUserData!.map((x) => x.toJson())),
    "story": story == null
        ? []
        : List<dynamic>.from(story!.map((x) => x.toJson())),
  };
}

class LiveUserDatum {
  int? id;
  String? roomId;
  int? userId;
  int? totalView;
  int? status;
  String? createdAt;
  String? updatedAt;
  int? isFake;

  LiveUserDatum({
    this.id,
    this.roomId,
    this.userId,
    this.totalView,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.isFake,
  });

  factory LiveUserDatum.fromJson(Map<String, dynamic> json) => LiveUserDatum(
    id: json["id"],
    roomId: json["room_id"],
    userId: json["user_id"],
    totalView: json["total_view"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    isFake: json["is_fake"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "room_id": roomId,
    "user_id": userId,
    "total_view": totalView,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "is_fake": isFake,
  };
}

class Story {
  int? id;
  int? userId;
  String? hashtagId;
  int? contentType;
  String? content;
  String? description;
  int? totalView;
  int? totalLike;
  int? totalDislike;
  int? totalShare;
  int? status;
  String? createdAt;
  String? updatedAt;
  int? isLike;
  int? isView;

  Story({
    this.id,
    this.userId,
    this.hashtagId,
    this.contentType,
    this.content,
    this.description,
    this.totalView,
    this.totalLike,
    this.totalDislike,
    this.totalShare,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.isLike,
    this.isView,
  });

  factory Story.fromJson(Map<String, dynamic> json) => Story(
    id: json["id"],
    userId: json["user_id"],
    hashtagId: json["hashtag_id"],
    contentType: json["content_type"],
    content: json["content"],
    description: json["description"],
    totalView: json["total_view"],
    totalLike: json["total_like"],
    totalDislike: json["total_dislike"],
    totalShare: json["total_share"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    isLike: json["is_like"],
    isView: json["is_view"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "hashtag_id": hashtagId,
    "content_type": contentType,
    "content": content,
    "description": description,
    "total_view": totalView,
    "total_like": totalLike,
    "total_dislike": totalDislike,
    "total_share": totalShare,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "is_like": isLike,
    "is_view": isView,
  };
}

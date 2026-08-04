// To parse this JSON data, do
//
//     final postContentUploadModel = postContentUploadModelFromJson(jsonString);

import 'dart:convert';

PostContentUploadModel postContentUploadModelFromJson(String str) =>
    PostContentUploadModel.fromJson(json.decode(str));

String postContentUploadModelToJson(PostContentUploadModel data) =>
    json.encode(data.toJson());

class PostContentUploadModel {
  int? status;
  String? message;
  Result? result;

  PostContentUploadModel({this.status, this.message, this.result});

  factory PostContentUploadModel.fromJson(Map<String, dynamic> json) =>
      PostContentUploadModel(
        status: json["status"],
        message: json["message"],
        result: json["result"] == null ? null : Result.fromJson(json["result"]),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "result": result?.toJson(),
  };
}

class Result {
  String? contentType;
  String? image;
  String? imageUrl;
  String? video;
  String? videoUrl;

  Result({
    this.contentType,
    this.image,
    this.imageUrl,
    this.video,
    this.videoUrl,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    contentType: json["content_type"],
    image: json["image"],
    imageUrl: json["image_url"],
    video: json["video"],
    videoUrl: json["video_url"],
  );

  Map<String, dynamic> toJson() => {
    "content_type": contentType,
    "image": image,
    "image_url": imageUrl,
    "video": video,
    "video_url": videoUrl,
  };
}

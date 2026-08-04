// To parse this JSON data, do
//
//     final uploadVideoModel = uploadVideoModelFromJson(jsonString);

import 'dart:convert';

UploadVideoModel uploadVideoModelFromJson(String str) =>
    UploadVideoModel.fromJson(json.decode(str));

String uploadVideoModelToJson(UploadVideoModel data) =>
    json.encode(data.toJson());

class UploadVideoModel {
  int? status;
  String? message;
  Result? result;

  UploadVideoModel({this.status, this.message, this.result});

  factory UploadVideoModel.fromJson(Map<String, dynamic> json) =>
      UploadVideoModel(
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
  String? directory;
  String? filePath;
  String? fullUrl;

  Result({this.directory, this.filePath, this.fullUrl});

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    directory: json["directory"],
    filePath: json["file_path"],
    fullUrl: json["full_url"],
  );

  Map<String, dynamic> toJson() => {
    "directory": directory,
    "file_path": filePath,
    "full_url": fullUrl,
  };
}

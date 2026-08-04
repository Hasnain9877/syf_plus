// To parse this JSON data, do
//
//     final videoChallengeModel = videoChallengeModelFromJson(jsonString);

import 'dart:convert';

VideoChallengeModel videoChallengeModelFromJson(String str) =>
    VideoChallengeModel.fromJson(json.decode(str));

String videoChallengeModelToJson(VideoChallengeModel data) =>
    json.encode(data.toJson());

class VideoChallengeModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  VideoChallengeModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory VideoChallengeModel.fromJson(Map<String, dynamic> json) =>
      VideoChallengeModel(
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
  String? name;
  String? description;
  String? image;
  String? audio;
  DateTime? startDate;
  DateTime? endDate;
  DateTime? resultDate;
  int? noOfWinners;
  String? rewardJson;
  int? status;
  String? createdAt;
  String? updatedAt;
  int? participantsCount;
  int? isParticipate;
  dynamic rewardArray;

  Result({
    this.id,
    this.name,
    this.description,
    this.image,
    this.audio,
    this.startDate,
    this.endDate,
    this.resultDate,
    this.noOfWinners,
    this.rewardJson,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.participantsCount,
    this.isParticipate,
    this.rewardArray,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    id: json["id"],
    name: json["name"],
    description: json["description"],
    image: json["image"],
    audio: json["audio"],
    startDate: json["start_date"] == null
        ? null
        : DateTime.parse(json["start_date"]),
    endDate: json["end_date"] == null ? null : DateTime.parse(json["end_date"]),
    resultDate: json["result_date"] == null
        ? null
        : DateTime.parse(json["result_date"]),
    noOfWinners: json["no_of_winners"],
    rewardJson: json["reward_json"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    participantsCount: json["participants_count"],
    isParticipate: json["is_participate"],
    rewardArray: json["reward_array"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "description": description,
    "image": image,
    "audio": audio,
    "start_date":
        "${startDate!.year.toString().padLeft(4, '0')}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}",
    "end_date":
        "${endDate!.year.toString().padLeft(4, '0')}-${endDate!.month.toString().padLeft(2, '0')}-${endDate!.day.toString().padLeft(2, '0')}",
    "result_date":
        "${resultDate!.year.toString().padLeft(4, '0')}-${resultDate!.month.toString().padLeft(2, '0')}-${resultDate!.day.toString().padLeft(2, '0')}",
    "no_of_winners": noOfWinners,
    "reward_json": rewardJson,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "participants_count": participantsCount,
    "is_participate": isParticipate,
    "reward_array": rewardArray,
  };
}

class RewardArray {
  String? the1;
  String? the2;
  String? the3;
  String? the4;

  RewardArray({this.the1, this.the2, this.the3, this.the4});

  factory RewardArray.fromJson(Map<String, dynamic> json) => RewardArray(
    the1: json["1"],
    the2: json["2"],
    the3: json["3"],
    the4: json["4"],
  );

  Map<String, dynamic> toJson() => {"1": the1, "2": the2, "3": the3, "4": the4};

  Map<int, String?> toMap() {
    return {1: the1, 2: the2, 3: the3, 4: the4}
      ..removeWhere((key, value) => value == null || value.isEmpty);
  }
}

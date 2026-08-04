// To parse this JSON data, do
//
//     final challengeParticipantsModel = challengeParticipantsModelFromJson(jsonString);

import 'dart:convert';

ChallengeParticipantsModel challengeParticipantsModelFromJson(String str) =>
    ChallengeParticipantsModel.fromJson(json.decode(str));

String challengeParticipantsModelToJson(ChallengeParticipantsModel data) =>
    json.encode(data.toJson());

class ChallengeParticipantsModel {
  int? status;
  String? message;
  List<Result>? result;
  int? totalRows;
  int? totalPage;
  int? currentPage;
  bool? morePage;

  ChallengeParticipantsModel({
    this.status,
    this.message,
    this.result,
    this.totalRows,
    this.totalPage,
    this.currentPage,
    this.morePage,
  });

  factory ChallengeParticipantsModel.fromJson(Map<String, dynamic> json) =>
      ChallengeParticipantsModel(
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
  int? isParticipate;
  dynamic rewardArray;
  List<Participant>? participants;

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
    this.isParticipate,
    this.rewardArray,
    this.participants,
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
    isParticipate: json["is_participate"],
    rewardArray: json["reward_array"],
    participants: json["participants"] == null
        ? []
        : List<Participant>.from(
            json["participants"]!.map((x) => Participant.fromJson(x)),
          ),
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
    "is_participate": isParticipate,
    "reward_array": rewardArray?.toJson(),
    "participants": participants == null
        ? []
        : List<dynamic>.from(participants!.map((x) => x.toJson())),
  };
}

class Participant {
  int? id;
  int? userId;
  int? challengeId;
  String? image;
  String? video;
  int? totalView;
  int? totalLike;
  int? totalShare;
  int? reward;
  int? rank;
  int? status;
  String? createdAt;
  String? updatedAt;
  int? isUserLike;
  int? isFollow;
  int? isLive;
  int? isStory;
  int? isBookmark;
  String? fullName;
  String? userName;
  int? isVerified;
  String? firebaseId;
  String? userImage;
  int? totalComment;

  Participant({
    this.id,
    this.userId,
    this.challengeId,
    this.image,
    this.video,
    this.totalView,
    this.totalLike,
    this.totalShare,
    this.reward,
    this.rank,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.isUserLike,
    this.isFollow,
    this.isLive,
    this.isStory,
    this.isBookmark,
    this.fullName,
    this.userName,
    this.isVerified,
    this.firebaseId,
    this.userImage,
    this.totalComment,
  });

  factory Participant.fromJson(Map<String, dynamic> json) => Participant(
    id: json["id"],
    userId: json["user_id"],
    challengeId: json["challenge_id"],
    image: json["image"],
    video: json["video"],
    totalView: json["total_view"],
    totalLike: json["total_like"],
    totalShare: json["total_share"],
    reward: json["reward"],
    rank: json["rank"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    isUserLike: json["is_user_like"],
    isFollow: json["is_follow"],
    isLive: json["is_live"],
    isStory: json["is_story"],
    isBookmark: json["is_bookmark"],
    fullName: json["full_name"],
    userName: json["user_name"],
    isVerified: json["is_verified"],
    firebaseId: json["firebase_id"],
    userImage: json["user_image"],
    totalComment: json["total_comment"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "challenge_id": challengeId,
    "image": image,
    "video": video,
    "total_view": totalView,
    "total_like": totalLike,
    "total_share": totalShare,
    "reward": reward,
    "rank": rank,
    "status": status,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "is_user_like": isUserLike,
    "is_follow": isFollow,
    "is_live": isLive,
    "is_story": isStory,
    "is_bookmark": isBookmark,
    "full_name": fullName,
    "user_name": userName,
    "is_verified": isVerified,
    "firebase_id": firebaseId,
    "user_image": userImage,
    "total_comment": totalComment,
  };
}

class RewardArray {
  String? the1;
  String? the2;
  String? the3;
  String? the4;

  RewardArray({this.the1, this.the2, this.the3, this.the4});

  factory RewardArray.fromJson(Map<String, dynamic>? json) {
    if (json == null) return RewardArray();

    return RewardArray(
      the1: json["1"]?.toString(),
      the2: json["2"]?.toString(),
      the3: json["3"]?.toString(),
      the4: json["4"]?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {"1": the1, "2": the2, "3": the3, "4": the4};
  }

  /// Convert reward object → map for UI
  Map<int, String> toMap() {
    final map = <int, String>{};

    if (the1 != null && the1!.isNotEmpty) map[1] = the1!;
    if (the2 != null && the2!.isNotEmpty) map[2] = the2!;
    if (the3 != null && the3!.isNotEmpty) map[3] = the3!;
    if (the4 != null && the4!.isNotEmpty) map[4] = the4!;

    return map;
  }
}

import 'package:hive_ce/hive_ce.dart';

@HiveType(typeId: 0)
class DownloadItem extends HiveObject {
  @HiveField(0)
  int? id;
  @HiveField(1)
  String? portraitImg;
  @HiveField(2)
  String? content;
  @HiveField(3)
  String? title;
  @HiveField(4)
  String? isDownload;
  @HiveField(5)
  String? createdAt;
  @HiveField(6)
  String? userName;
  @HiveField(7)
  String? isVerified;
  @HiveField(8)
  int? totalView;
  @HiveField(9)
  String? userImage;
  @HiveField(10)
  String? savedDir;
  @HiveField(11)
  String? savedFile;
  @HiveField(12)
  String? address;

  DownloadItem({
    this.id,
    this.portraitImg,
    this.content,
    this.title,
    this.isDownload,
    this.createdAt,
    this.userName,
    this.isVerified,
    this.totalView,
    this.userImage,
    this.savedDir,
    this.savedFile,
    this.address,
  });

  factory DownloadItem.fromJson(Map<String, dynamic> json) => DownloadItem(
    id: json["id"],
    portraitImg: json["portraitImg"],
    content: json["content"],
    title: json["title"],
    isDownload: json["isDownload"],
    createdAt: json["createdAt"],
    userName: json["thumbnail_img"],
    isVerified: json["landscape_img"],
    totalView: json["total_view"],
    userImage: json["avg_rating"],
    savedDir: json["savedDir"],
    savedFile: json["savedFile"],
    address: json["address"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "portraitImg": portraitImg,
    "content": content,
    "title": title,
    "isDownload": isDownload,
    "createdAt": createdAt,
    "thumbnail_img": userName,
    "landscape_img": isVerified,
    "total_view": totalView,
    "avg_rating": userImage,
    "savedDir": savedDir,
    "savedFile": savedFile,
    "address": address,
  };
}

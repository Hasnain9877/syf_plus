class ChatUserModel {
  final String? id;
  final String? biodata;
  final String? chattingWith;
  final String? createdAt;
  final String? updatedAt;
  final String? pushToken;
  final String? email;
  final String? name;
  final String? photoUrl;
  final String? userid;
  final String? userName;
  final String? mobileNumber;
  final String? status;

  ChatUserModel({
    this.id,
    this.biodata,
    this.chattingWith,
    this.createdAt,
    this.updatedAt,
    this.pushToken,
    this.email,
    this.name,
    this.photoUrl,
    this.userid,
    this.userName,
    this.mobileNumber,
    this.status,
  });

  /// Convert Model → JSON
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "bioData": biodata,
      "chattingWith": chattingWith,
      "createdAt": createdAt,
      "updatedAt": updatedAt,
      "pushToken": pushToken,
      "email": email,
      "name": name,
      "profileurl": photoUrl,
      "userid": userid,
      "username": userName,
      "mobileNumber": mobileNumber,
      "status": status,
    };
  }

  /// Convert Firestore Doc → Model
  factory ChatUserModel.fromMap(Map<String, dynamic> map) {
    return ChatUserModel(
      id: map["id"] ?? "",
      biodata: map["biodata"] ?? "",
      chattingWith: map["chattingWith"] ?? "",
      createdAt: map["createdAt"] ?? "",
      updatedAt: map["updatedAt"] ?? "",
      pushToken: map["pushToken"] ?? "",
      email: map["email"] ?? "",
      name: map["name"] ?? "",
      photoUrl: map["profileurl"] ?? "",
      userid: map["userid"] ?? "",
      userName: map["username"] ?? "",
      mobileNumber: map["mobileNumber"] ?? "",
      status: map["status"] ?? "",
    );
  }
}

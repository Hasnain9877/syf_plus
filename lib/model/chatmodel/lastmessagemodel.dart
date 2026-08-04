class LastMessage {
  String name;
  String photo;
  String content;
  String idFrom;
  String idTo;
  bool read;
  String timestamp;
  int type;

  LastMessage({
    required this.name,
    required this.photo,
    required this.content,
    required this.idFrom,
    required this.idTo,
    required this.read,
    required this.timestamp,
    required this.type,
  });

  /// Convert model → JSON (for Firestore)
  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "profileurl": photo,
      "content": content,
      "idFrom": idFrom,
      "idTo": idTo,
      "read": read,
      "timestamp": timestamp,
      "type": type,
    };
  }

  /// Convert Firestore map → Model
  factory LastMessage.fromMap(Map<String, dynamic> data) {
    return LastMessage(
      name: data["name"]?.toString() ?? "",
      photo: data["profileurl"]?.toString() ?? "",
      content: data["content"]?.toString() ?? "",
      idFrom: data["idFrom"]?.toString() ?? "",
      idTo: data["idTo"]?.toString() ?? "",
      read: data["read"] is bool ? data["read"] : false,
      timestamp: data["timestamp"]?.toString() ?? "",
      type: data["type"] is int
          ? data["type"]
          : int.tryParse(data["type"]?.toString() ?? "0") ?? 0,
    );
  }
}

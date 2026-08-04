class VotingHostModel {
  int id;
  int contestId;
  String name;
  String description;
  String? image;
  int status;
  int voteCount;
  bool hasVoted;

  VotingHostModel({
    required this.id,
    required this.contestId,
    required this.name,
    required this.description,
    required this.image,
    required this.status,
    required this.voteCount,
    required this.hasVoted,
  });

  factory VotingHostModel.fromJson(Map<String, dynamic> json) {
    return VotingHostModel(
      id: _toInt(json["id"]),
      contestId: _toInt(json["contest_id"]),
      name: _toText(json["name"]),
      description: _toText(json["description"]),
      image: _toNullableText(json["image"] ?? json["image_url"]),
      status: _toInt(json["status"]),
      voteCount: _toInt(json["vote_count"] ?? json["total_votes"]),
      hasVoted: _toBool(json["has_voted"]),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      return double.tryParse(value)?.toInt() ?? 0;
    }
    return 0;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;
    if (value is String) {
      final text = value.toLowerCase().trim();
      return text == "true" || text == "1" || text == "yes";
    }
    return false;
  }

  static String _toText(dynamic value) {
    return value?.toString() ?? "";
  }

  static String? _toNullableText(dynamic value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty || text == "null") return null;
    return text;
  }
}

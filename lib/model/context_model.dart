class ContestModel {
  int id;
  String title;
  String description;
  int votePrice;
  String startDate;
  String endDate;
  String? image;
  int status;
  int totalHosts;

  ContestModel({
    required this.id,
    required this.title,
    required this.description,
    required this.votePrice,
    required this.startDate,
    required this.endDate,
    required this.image,
    required this.status,
    required this.totalHosts,
  });

  factory ContestModel.fromJson(Map<String, dynamic> json) {
    return ContestModel(
      id: _toInt(json["id"]),
      title: _toText(json["title"]),
      description: _toText(json["description"]),
      votePrice: _toInt(json["vote_price"]),
      startDate: _toText(json["start_date"]),
      endDate: _toText(json["end_date"]),
      image: _toNullableText(json["image"] ?? json["image_url"]),
      status: _toInt(json["status"]),
      totalHosts: _toInt(json["total_hosts"]),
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

  static String _toText(dynamic value) {
    return value?.toString() ?? "";
  }

  static String? _toNullableText(dynamic value) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty || text == "null") return null;
    return text;
  }
}

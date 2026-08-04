class VotingCategoryModel {
  final int id;
  final int contestId;
  final String name;
  final String? image;
  final String description;
  final int status;
  final int totalNominees;

  VotingCategoryModel({
    required this.id,
    required this.contestId,
    required this.name,
    this.image,
    required this.description,
    required this.status,
    required this.totalNominees,
  });

  factory VotingCategoryModel.fromJson(Map<String, dynamic> json) {
    return VotingCategoryModel(
      id: json['id'] ?? 0,
      contestId: json['contest_id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image']?.toString(),
      description: json['description']?.toString() ?? '',
      status: json['status'] ?? 1,
      totalNominees: _toInt(json['total_nominees'] ?? json['hosts_count']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}

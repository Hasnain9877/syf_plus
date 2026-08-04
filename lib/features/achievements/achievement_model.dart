class Achievement {
  const Achievement({required this.id, required this.title, required this.message, required this.metric, required this.milestone, required this.earnedAt, this.coverUrl});
  final int id; final String title; final String message; final String metric; final int milestone; final DateTime? earnedAt; final String? coverUrl;
  factory Achievement.fromJson(Map<String,dynamic> json)=>Achievement(
    id:int.tryParse('${json['id']}')??0,title:'${json['title']??''}',message:'${json['message']??''}',metric:'${json['metric']??''}',
    milestone:int.tryParse('${json['milestone']}')??0,earnedAt:DateTime.tryParse('${json['earned_at']??''}'),coverUrl:json['cover_url']?.toString());
}

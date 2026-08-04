class AgoraTokenModel {
  final int status;
  final String message;
  final AgoraTokenResult? result;

  AgoraTokenModel({required this.status, required this.message, this.result});

  factory AgoraTokenModel.fromJson(Map<String, dynamic> json) {
    return AgoraTokenModel(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      result: json['result'] != null
          ? AgoraTokenResult.fromJson(json['result'])
          : null,
    );
  }
}

class AgoraTokenResult {
  final String token;
  final String appId;
  final String channelName;
  final int uid;
  final int role;
  final String expiresAt;

  AgoraTokenResult({
    required this.token,
    required this.appId,
    required this.channelName,
    required this.uid,
    required this.role,
    required this.expiresAt,
  });

  factory AgoraTokenResult.fromJson(Map<String, dynamic> json) {
    return AgoraTokenResult(
      token: json['token'] ?? '',
      appId: json['app_id'] ?? '',
      channelName: json['channel_name'] ?? '',
      uid: json['uid'] ?? 0,
      role: json['role'] ?? 1,
      expiresAt: json['expires_at'] ?? '',
    );
  }
}

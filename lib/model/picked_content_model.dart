class PickedMediaModel {
  String? assetId;
  String? contentType;
  String? image;
  String? videoName;
  String? imageContentUrl;
  String? videoContentUrl;
  bool isCameraCapture;

  PickedMediaModel({
    required this.assetId,
    required this.contentType,
    required this.image,
    required this.videoName,
    required this.imageContentUrl,
    required this.videoContentUrl,
    this.isCameraCapture = false,
  });

  Map<String, dynamic> toJson() => {
    "asset_id": assetId,
    "content_type": contentType,
    "image": image,
    "videoName": videoName,
    "content_url": imageContentUrl,
    "videoContentUrl": videoContentUrl,
  };
}

class PickedModel {
  String? contentType;
  String? image;
  String? video;

  PickedModel({
    required this.contentType,
    required this.image,
    required this.video,
  });

  Map<String, dynamic> toJson() => {
    "content_type": contentType,
    "image": image,
    "video": video,
  };
}

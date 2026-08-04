class CreatorCameraResult {
  final String path;
  final bool isVideo;
  final String filterName;

  const CreatorCameraResult({
    required this.path,
    required this.isVideo,
    this.filterName = 'Original',
  });
}

import '../services/music_api_service.dart';

/// Data-access boundary for the music feature.
///
/// Existing screens can migrate from direct [MusicApiService] calls to this
/// repository incrementally without changing the backend implementation.
class MusicRepository {
  MusicRepository({MusicApiService? apiService})
      : _apiService = apiService ?? MusicApiService();

  final MusicApiService _apiService;

  MusicApiService get apiService => _apiService;
}

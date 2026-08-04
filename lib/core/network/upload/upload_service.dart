import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as path;
import '../api_client.dart';

class UploadFile {
  const UploadFile({required this.field, required this.file, this.contentType});
  final String field;
  final File file;
  final DioMediaType? contentType;
}

class UploadService {
  UploadService({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;
  final Dio _dio;

  Future<Response<dynamic>> upload({
    required String endpoint,
    required Map<String, dynamic> fields,
    required List<UploadFile> files,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    final data = Map<String, dynamic>.from(fields);
    for (final upload in files) {
      data[upload.field] = await MultipartFile.fromFile(
        upload.file.path,
        filename: path.basename(upload.file.path),
        contentType: upload.contentType,
      );
    }
    return _dio.post(
      endpoint,
      data: FormData.fromMap(data),
      onSendProgress: onSendProgress,
      cancelToken: cancelToken,
    );
  }

  Future<Response<dynamic>> uploadImage({required String endpoint, required File image, Map<String, dynamic> fields = const {}, String field = 'image', ProgressCallback? onProgress}) =>
      upload(endpoint: endpoint, fields: fields, files: [UploadFile(field: field, file: image)], onSendProgress: onProgress);

  Future<Response<dynamic>> uploadVideo({required String endpoint, required File video, File? thumbnail, Map<String, dynamic> fields = const {}, ProgressCallback? onProgress}) =>
      upload(endpoint: endpoint, fields: fields, files: [UploadFile(field: 'video', file: video), if (thumbnail != null) UploadFile(field: 'thumbnail', file: thumbnail)], onSendProgress: onProgress);

  Future<Response<dynamic>> uploadMusic({required String endpoint, required File audio, File? artwork, Map<String, dynamic> fields = const {}, ProgressCallback? onProgress}) =>
      upload(endpoint: endpoint, fields: fields, files: [UploadFile(field: 'audio', file: audio), if (artwork != null) UploadFile(field: 'artwork', file: artwork)], onSendProgress: onProgress);
}

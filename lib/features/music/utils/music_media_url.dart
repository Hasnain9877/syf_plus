import '../../../utils/constant.dart';

String firstNonEmpty(Iterable<dynamic> values) {
  for (final value in values) {
    final text = value?.toString().trim() ?? '';
    if (text.isNotEmpty && text.toLowerCase() != 'null') return text;
  }
  return '';
}

/// Converts every Music API media value into one canonical public URL.
///
/// The Laravel project lives in the hosting account root, but public media is
/// exposed by Apache as `/storage/...`. Older API responses may still contain
/// `/public/storage/...`; those are cleaned here so every Music screen loads
/// the same URL.
String musicMediaUrl(dynamic value) {
  var path = value?.toString().trim() ?? '';
  if (path.isEmpty || path.toLowerCase() == 'null') return '';

  path = path.replaceAll('\\', '/');
  if (path.startsWith('data:')) return path;
  if (path.startsWith('//')) path = 'https:$path';

  final apiUri = Uri.tryParse(Constant.baseurl);
  if (apiUri == null || apiUri.host.isEmpty) return path;
  final origin = '${apiUri.scheme}://${apiUri.host}${apiUri.hasPort ? ':${apiUri.port}' : ''}';

  final absolute = Uri.tryParse(path);
  if (absolute != null && absolute.hasScheme && absolute.host.isNotEmpty) {
    var absolutePath = absolute.path.replaceAll(RegExp(r'/+'), '/');
    absolutePath = absolutePath.replaceFirst(RegExp(r'^/public/'), '/');

    // Keep remote CDN URLs untouched. Canonicalize only URLs served by our API host.
    if (absolute.host != apiUri.host) return path;

    return absolute.replace(
      scheme: apiUri.scheme,
      path: absolutePath,
      query: absolute.query.isEmpty ? null : absolute.query,
    ).toString();
  }

  path = path.replaceFirst(RegExp(r'^/+'), '');
  path = path.replaceFirst(RegExp(r'^public/'), '');

  if (path.startsWith('storage/') || path.startsWith('uploads/') || path.startsWith('assets/')) {
    return '$origin/$path';
  }

  return '$origin/storage/$path';
}

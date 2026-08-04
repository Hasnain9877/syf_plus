import '../../../utils/constant.dart';

class AuthHeaders {
  const AuthHeaders._();

  static Map<String, dynamic> current({bool includeSocialIdentity = true}) {
    final token = Constant.webToken ?? '';
    return {
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      if (includeSocialIdentity) ...{
        'X-Social-User-Id': Constant.userID ?? '',
        'X-Social-User-ID': Constant.userID ?? '',
        'X-Social-User-Name': Constant.fullName ?? '',
        'X-Social-User-Email': Constant.email ?? '',
        'X-Social-User-Image': Constant.userImage ?? '',
      },
    };
  }
}

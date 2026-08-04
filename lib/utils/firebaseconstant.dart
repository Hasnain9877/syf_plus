import '/utils/constant.dart';

class FirestoreConstants {
  /* Firestore */
  static String pathUserCollection =
      "users_${Constant.appName.toLowerCase().replaceAll(RegExp(r' '), '_')}";
  /* Message Collection create */
  static String pathMessageCollection =
      "chatrooms_${Constant.appName.toLowerCase().replaceAll(RegExp(r' '), '_')}";
  /* Request collection  */
  static String pathChatRequestCollection =
      "chat_requests_${Constant.appName.toLowerCase().replaceAll(RegExp(r' '), '_')}";

  /* Chat Request Status */
  static const String statusPending = "0";
  static const String statusAccepted = "2";
  static const String statusRejected = "3";
}

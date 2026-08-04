import 'dart:convert';
import '../localization/localization_service.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import '../model/agora_token_model.dart';
import '../model/base_model.dart';
import '/model/subscribe_user_list_model.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:provider/provider.dart';
import '../model/challenge_participants_model.dart';
import '../model/download_item.dart';
import '../model/user_gift_model.dart';
import '../model/video_challenge_model.dart';
import '../provider/showdownloadprovider.dart';
import '../utils/utils.dart';
import '/livestream/fetchgiftmodel.dart';
import '/livestream/liveuserlistmodel.dart';
import '/model/addcommentmodel.dart';
import '/model/ads_bookmark_model.dart';
import '/model/coinpackagemodel.dart';
import '/model/cointransactionlistmodel.dart';
import '/model/feedcontentmodel.dart';
import '/model/hastagmodel.dart';
import '/model/introscreenmodel.dart';
import '/model/musicmodel.dart';
import '/model/postcontentuploadmodel.dart';
import '/model/feedmodel.dart';
import '/model/search_model.dart';
import '/model/sociallinkmodel.dart';
import '/model/storymodel.dart';
import '/model/transactionlistmodel.dart';
import '/model/uploadvideomodel.dart';
import '/model/user_highlight_content_model.dart';
import '/model/useradsmodel.dart';
import '/model/userblockmodel.dart';
import '/model/userlistmodel.dart';
import '/model/userreportmodel.dart';
import '/model/getnotificationmodel.dart';
import '/model/getpagesmodel.dart';
import '/model/packagemodel.dart';
import '/model/paymentoptionmodel.dart';
import '/model/shortmodel.dart';
import '/model/withdrawalrequestmodel.dart';
import '/model/commentmodel.dart';
import '/model/generalsettingmodel.dart';
import '/model/loginmodel.dart';
import '/model/profilemodel.dart';
import '/model/successmodel.dart';
import '/utils/constant.dart';
import '/utils/sharedpre.dart';
import 'package:path/path.dart' as path;
import 'push_notification_service.dart';
import '../core/network/api_client.dart';
import '../services/syf_video_download_processor.dart';

class ApiService {
  String baseurl = Constant.baseurl;
  late Dio dio;

  ApiService({Dio? client}) {
    dio = client ?? ApiClient.instance.dio;
  }

  Future<String> _liveDeviceToken() async {
    final value = await SharedPre().read('devicetoken');
    return value?.toString() ?? '';
  }



  /// Lightweight authenticated wallet refresh used by every balance surface.
  Future<int> coinWalletBalance() async {
    final userId = int.tryParse(Constant.userID ?? '');
    final deviceToken = await _liveDeviceToken();
    if (userId == null || deviceToken.isEmpty) return 0;
    final response = await dio.post('${baseurl}coin-web/wallet-balance', data: FormData.fromMap({
      'user_id': userId,
      'device_token': deviceToken,
    }));
    final data = response.data;
    if (data is Map && data['status'] == 200 && data['result'] is List && data['result'].isNotEmpty) {
      return int.tryParse(data['result'][0]['wallet_balance'].toString()) ?? 0;
    }
    throw StateError(data is Map ? (data['message']?.toString() ?? 'Wallet refresh failed.') : 'Wallet refresh failed.');
  }

  /// Creates a short-lived, single-use URL that signs the current app user
  /// into the standalone SYF Plus coin website without another password prompt.
  Future<String> createCoinWebLoginUrl() async {
    final userId = int.tryParse(Constant.userID ?? '');
    final deviceToken = await _liveDeviceToken();
    if (userId == null || userId < 1 || deviceToken.isEmpty) {
      throw StateError('Your login session is unavailable. Please sign in again.');
    }

    final response = await dio.post(
      '${baseurl}coin-web/create-login-url',
      data: FormData.fromMap({
        'user_id': userId,
        'device_token': deviceToken,
      }),
    );

    final data = response.data;
    if (data is! Map || data['status'] != 200) {
      throw StateError(
        data is Map ? (data['message']?.toString() ?? 'Unable to open coin store.') : 'Unable to open coin store.',
      );
    }

    final result = data['result'];
    final first = result is List && result.isNotEmpty ? result.first : null;
    final url = first is Map ? first['url']?.toString() : null;
    final parsed = url == null ? null : Uri.tryParse(url);
    if (parsed == null || !parsed.isAbsolute || parsed.host.toLowerCase() != 'syfplus.com' || !parsed.path.startsWith('/coins')) {
      throw StateError('The coin store returned an invalid login link.');
    }
    return url!;
  }


  /// Creates a short-lived, single-use URL that signs the current app user
  /// into the dedicated SYF Plus payout website without another login prompt.
  Future<String> createPayoutWebLoginUrl() async {
    final userId = int.tryParse(Constant.userID ?? '');
    final deviceToken = await _liveDeviceToken();
    if (userId == null || userId < 1 || deviceToken.isEmpty) {
      throw StateError('Your login session is unavailable. Please sign in again.');
    }

    // Keep the preferred route first. The fallbacks make this Flutter build
    // compatible with earlier backend package route names.
    const endpoints = <String>[
      'coin-web/create-payout-login-url',
      'payout-web/create-login-url',
      'payout/create-login-url',
      'exchange/create-login-url',
    ];

    DioException? lastNetworkError;
    for (final endpoint in endpoints) {
      try {
        final response = await dio.post(
          '$baseurl$endpoint',
          data: FormData.fromMap({
            'user_id': userId,
            'device_token': deviceToken,
          }),
        );

        final data = response.data;
        if (data is! Map || data['status'] != 200) {
          final message = data is Map ? data['message']?.toString() : null;
          // A missing route may be returned as JSON by some installations.
          // Continue to the next compatible route only for route-like errors.
          if (response.statusCode == 404 ||
              (message?.toLowerCase().contains('not found') ?? false)) {
            continue;
          }
          throw StateError(message ?? 'Unable to open the payout website.');
        }

        final result = data['result'];
        final first = result is List && result.isNotEmpty ? result.first : null;
        final url = first is Map ? first['url']?.toString() : null;
        final parsed = url == null ? null : Uri.tryParse(url);
        if (parsed == null ||
            !parsed.isAbsolute ||
            parsed.host.toLowerCase() != 'syfplus.com' ||
            !parsed.path.startsWith('/payout')) {
          throw StateError('The payout service returned an invalid login link.');
        }
        return url!;
      } on DioException catch (error) {
        lastNetworkError = error;
        if (error.response?.statusCode == 404) continue;
        final responseData = error.response?.data;
        final message = responseData is Map
            ? responseData['message']?.toString()
            : null;
        throw StateError(message ?? 'Unable to connect to the payout service.');
      }
    }

    if (lastNetworkError != null) {
      throw StateError(
        'Automatic payout login is not enabled on the server yet. Install the payout SSO backend update.',
      );
    }
    throw StateError(
      'Automatic payout login is not enabled on the server yet. Install the payout SSO backend update.',
    );
  }

  Future<AgoraTokenModel> generateAgoraToken({
    required String channelName,
    int? userId,
    int role = 1,
  }) async {
    final resolvedUserId = userId ?? int.tryParse(Constant.userID ?? '');
    final deviceToken = (await _liveDeviceToken()).trim();
    final room = channelName.trim();

    if (resolvedUserId == null || resolvedUserId < 1) {
      return AgoraTokenModel(
        status: 401,
        message: 'Your login session is unavailable. Please sign in again.',
        result: null,
      );
    }
    if (deviceToken.isEmpty) {
      return AgoraTokenModel(
        status: 401,
        message: 'Your device session is unavailable. Please sign in again.',
        result: null,
      );
    }
    if (room.isEmpty) {
      return AgoraTokenModel(
        status: 422,
        message: 'The live room ID is missing.',
        result: null,
      );
    }

    final params = <String, dynamic>{
      'channel_name': room,
      'user_id': resolvedUserId,
      'role': role,
      'device_token': deviceToken,
    };

    // A viewer may open the room while the host is moving from STARTING to
    // LIVE. Retry only temporary live-state/network failures; never retry 401,
    // 403 or validation errors.
    const retryDelays = <Duration>[
      Duration.zero,
      Duration(milliseconds: 700),
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 3),
    ];

    AgoraTokenModel? lastFailure;
    for (var attempt = 0; attempt < retryDelays.length; attempt++) {
      if (retryDelays[attempt] != Duration.zero) {
        await Future<void>.delayed(retryDelays[attempt]);
      }
      try {
        final response = await dio.post(
          '${baseurl}generate-agora-token',
          data: FormData.fromMap(params),
          options: Options(
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 20),
          ),
        );
        final value = response.data;
        if (value is Map<String, dynamic>) {
          return AgoraTokenModel.fromJson(value);
        }
        if (value is Map) {
          return AgoraTokenModel.fromJson(Map<String, dynamic>.from(value));
        }
        return AgoraTokenModel(
          status: response.statusCode ?? 500,
          message: 'The live server returned an invalid response.',
          result: null,
        );
      } on DioException catch (e) {
        final status = e.response?.statusCode ?? 0;
        final body = e.response?.data;
        String message = 'Unable to connect to the live server.';
        if (body is Map) {
          message = (body['message'] ?? body['errors'] ?? message).toString();
        } else if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout) {
          message = 'The live server took too long to respond. Please retry.';
        } else if ((e.message ?? '').trim().isNotEmpty) {
          message = e.message!.trim();
        }

        lastFailure = AgoraTokenModel(
          status: status == 0 ? 503 : status,
          message: message,
          result: null,
        );

        final responseIsJson = body is Map;
        final temporaryState = responseIsJson && (status == 404 || status == 409);
        final temporaryNetwork = status == 0 ||
            status == 408 ||
            status == 429 ||
            status == 500 ||
            status == 502 ||
            status == 503 ||
            status == 504;
        final canRetryNetwork = temporaryNetwork && attempt < 1;
        if ((!temporaryState && !canRetryNetwork) ||
            attempt == retryDelays.length - 1) {
          return lastFailure;
        }
      }
    }

    return lastFailure ??
        AgoraTokenModel(
          status: 500,
          message: 'Unable to generate Agora token.',
          result: null,
        );
  }

  Future<SuccessModel> authorizeLivePublisher({
    required String roomId,
    required String guestUserId,
  }) async {
    final deviceToken = await _liveDeviceToken();
    final response = await dio.post(
      '${baseurl}authorize-live-publisher',
      data: FormData.fromMap({
        'user_id': Constant.userID,
        'room_id': roomId,
        'guest_user_id': guestUserId,
        'device_token': deviceToken,
      }),
    );
    return SuccessModel.fromJson(response.data);
  }

  Future<SuccessModel> revokeLivePublisher({
    required String roomId,
    required String guestUserId,
  }) async {
    final deviceToken = await _liveDeviceToken();
    final response = await dio.post(
      '${baseurl}revoke-live-publisher',
      data: FormData.fromMap({
        'user_id': Constant.userID,
        'room_id': roomId,
        'guest_user_id': guestUserId,
        'device_token': deviceToken,
      }),
    );
    return SuccessModel.fromJson(response.data);
  }

  Future<GeneralsettingModel> generalsetting() async {
    GeneralsettingModel generalsettingModel;
    String apiname = "general_setting";
    Response response = await dio.post('$baseurl$apiname');
    generalsettingModel = GeneralsettingModel.fromJson(response.data);
    return generalsettingModel;
  }

  Future<IntroScreenModel> getOnboardingScreen() async {
    IntroScreenModel introScreenModel;
    String apiName = "get_onboarding_screen";
    Response response = await dio.post('$baseurl$apiName');
    introScreenModel = IntroScreenModel.fromJson(response.data);
    return introScreenModel;
  }

  Future<SuccessModel> goLive(String roomId) async {
    final deviceToken = await _liveDeviceToken();
    FormData formData = FormData.fromMap({
      'user_id': Constant.userID,
      'room_id': roomId,
      'device_token': deviceToken,
    });
    String apiName = "go_live";

    Response response = await dio.post('$baseurl$apiName', data: formData);
    return SuccessModel.fromJson(response.data); //this is error pointed in logcat/error log
  }

  Future<SuccessModel> activateLive(String roomId) async {
    final deviceToken = await _liveDeviceToken();
    final response = await dio.post(
      '${baseurl}activate_live',
      data: FormData.fromMap({
        'user_id': Constant.userID,
        'room_id': roomId,
        'device_token': deviceToken,
      }),
    );
    return SuccessModel.fromJson(response.data);
  }

  Future<void> failLiveStart(String roomId) async {
    final deviceToken = await _liveDeviceToken();
    await dio.post(
      '${baseurl}fail_live_start',
      data: FormData.fromMap({
        'user_id': Constant.userID,
        'room_id': roomId,
        'device_token': deviceToken,
      }),
    );
  }

  Future<void> updateLiveConnection(String roomId, String state) async {
    final deviceToken = await _liveDeviceToken();
    await dio.post(
      '${baseurl}update_live_connection',
      data: FormData.fromMap({
        'user_id': Constant.userID,
        'room_id': roomId,
        'device_token': deviceToken,
        'connection_state': state,
      }),
    );
  }

  Future<void> sendLiveHeartbeat(String roomId) async {
    final deviceToken = await _liveDeviceToken();
    await dio.post(
      '${baseurl}live_heartbeat',
      data: FormData.fromMap({
        'user_id': Constant.userID,
        'room_id': roomId,
        'device_token': deviceToken,
      }),
    );
  }

  Future<Map<String, dynamic>> getLiveSessionStatus(String roomId) async {
    final deviceToken = await _liveDeviceToken();
    final response = await dio.post(
      '${baseurl}live_session_status',
      data: FormData.fromMap({
        'user_id': Constant.userID,
        'room_id': roomId,
        'device_token': deviceToken,
      }),
    );
    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> beginEndLive(String roomId) async {
    final deviceToken = await _liveDeviceToken();
    await dio.post(
      '${baseurl}begin_end_live',
      data: FormData.fromMap({
        'user_id': Constant.userID,
        'room_id': roomId,
        'device_token': deviceToken,
      }),
    );
  }

  Future<void> endLive(
    String roomId, {
    int totalView = 0,
    int totalGift = 0,
    int totalLiveChat = 0,
  }) async {
    final deviceToken = await _liveDeviceToken();
    FormData formData = FormData.fromMap({
      'user_id': Constant.userID,
      'room_id': roomId,
      'device_token': deviceToken,
      'total_view': totalView,
      'total_gift': totalGift,
      'total_live_chat': totalLiveChat,
    });
    String apiName = "end_live";

    await dio.post('$baseurl$apiName', data: formData);
  }

  Future<LoginModel> login(
    String type,
    firebaseId,
    email,
    password,
    contryCode,
    mobile,
    countryName,
    devicetype,
    devicetoken,
  ) async {
    LoginModel loginModel;
    String apiname = "login";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'type': type,
        "firebase_id": firebaseId,
        'email': email,
        "password": password,
        'country_code': contryCode,
        'mobile_number': mobile,
        'country_name': countryName,
        'device_type': devicetype,
        'device_token': devicetoken,
        ...AppLocalizationService.instance.registrationFields(),
      }),
    );

    loginModel = LoginModel.fromJson(response.data);
    return loginModel;
  }


  /* Registration API */
  Future<LoginModel> registration(
    String firebaseId,
    fullName,
    email,
    password,
    countrycode,
    mobile,
    countryName,
    devicetype,
    devicetoken,
  ) async {
    LoginModel loginModel;
    String apiname = "registration";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        "firebase_id": firebaseId,
        'full_name': fullName,
        'email': email,
        "password": password,
        'country_code': countrycode,
        'mobile_number': mobile,
        'country_name': countryName,
        'device_type': devicetype,
        'device_token': devicetoken,
        ...AppLocalizationService.instance.registrationFields(),
      }),
    );

    loginModel = LoginModel.fromJson(response.data);
    return loginModel;
  }

  Future<ProfileModel> profile(dynamic touserid) async {
    ProfileModel profileModel;
    String apiname = "get_profile";

    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? "0" : Constant.userID,
        'to_user_id': touserid,
      }),
    );
    profileModel = ProfileModel.fromJson(response.data);
    return profileModel;
  }

  Future<SuccessModel> changePassword(dynamic password, confirmPassword) async {
    SuccessModel profileModel;
    String apiname = "change_password";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? "0" : Constant.userID,
        'password': password,
        "confirm_password": confirmPassword,
      }),
    );
    profileModel = SuccessModel.fromJson(response.data);
    return profileModel;
  }

  Future<SuccessModel> sendVerificationRequest() async {
    SuccessModel profileModel;
    String apiname = "send_verification_request";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? "0" : Constant.userID,
      }),
    );
    profileModel = SuccessModel.fromJson(response.data);
    return profileModel;
  }

  Future<LoginModel> updateprofile(
    String firebaseId,
    userName,
    fullName,
    email,
    countrycode,
    mobile,
    countryName,
    description,
    devicetype,
    devicetoken,
    image,
  ) async {
    LoginModel updateprofileModel;
    String apiname = "update_profile";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? "0" : Constant.userID,
        "firebase_id": firebaseId,
        "user_name": userName,
        'full_name': fullName,
        'email': email,
        'country_code': countrycode,
        'mobile_number': mobile,
        'country_name': countryName,
        "description": description,
        'device_type': devicetype,
        'device_token': devicetoken,
        ...AppLocalizationService.instance.registrationFields(),
        "image": image.path != ""
            ? await MultipartFile.fromFile(
                image.path,
                filename: path.basename(image.path),
              )
            : "",
      }),
    );
    updateprofileModel = LoginModel.fromJson(response.data);
    return updateprofileModel;
  }

  Future<LoginModel> accountPrivacyResponse(
    String isPrivate,
    devicetype,
    devicetoken,
  ) async {
    LoginModel updateprofileModel;
    String apiname = "update_profile";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? "0" : Constant.userID,
        "is_private": isPrivate,
        'device_type': devicetype,
        'device_token': devicetoken,
        ...AppLocalizationService.instance.registrationFields(),
      }),
    );
    updateprofileModel = LoginModel.fromJson(response.data);
    return updateprofileModel;
  }

  Future<ShortModel> shrotslist(
    String type,
    dynamic pageNo, {
    reelId,
    latitude,
    longitude,
    showAd,
  }) async {
    /* 0- No Ad, 1- Ad */
    ShortModel shortModel;
    String apiname = "get_reels_list";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'type': type,
        'page_no': pageNo,
        "reel_id": reelId,
        "latitude": latitude,
        "longitude": longitude,
        "show_ad": showAd ?? "1",
        'random': 1,
      }),
    );
    shortModel = ShortModel.fromJson(response.data);
    return shortModel;
  }

  Future<PackageModel> package() async {
    PackageModel getpackageModel;
    String apiname = "get_package";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
      }),
    );
    getpackageModel = PackageModel.fromJson(response.data);
    return getpackageModel;
  }

  Future<GetpagesModel> getPages() async {
    GetpagesModel getpagesModel;
    String apiname = "get_pages";
    Response response = await dio.post('$baseurl$apiname');
    getpagesModel = GetpagesModel.fromJson(response.data);
    return getpagesModel;
  }

  Future<SocialLinkModel> getSocialLink() async {
    SocialLinkModel socialLinkModel;
    String apiname = "get_social_link";
    Response response = await dio.post('$baseurl$apiname');
    socialLinkModel = SocialLinkModel.fromJson(response.data);
    return socialLinkModel;
  }

  Future<SuccessModel> logout() async {
    SuccessModel successModel;
    String apiname = "logout";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
      }),
    );
    successModel = SuccessModel.fromJson(response.data);
    return successModel;
  }

  Future<SuccessModel> addRemoveRepost({
    required dynamic contentId,
    required dynamic contentType,
  }) async {
    final response = await dio.post(
      '${baseurl}add_remove_repost',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? '0' : (Constant.userID ?? ''),
        'content_id': contentId,
        'content_type': contentType,
      }),
    );
    return SuccessModel.fromJson(response.data);
  }

  Future<SuccessModel> followUnfollow(dynamic toUserId) async {
    SuccessModel successModel;
    String apiname = "add_remove_follow";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'to_user_id': toUserId,
      }),
    );
    successModel = SuccessModel.fromJson(response.data);
    return successModel;
  }

  Future<SuccessModel> addView(
    dynamic contenttype,
    contentid, {
    duration,
    String? musicId,
    int musicStartMs = 0,
    int musicEndMs = 0,
  }) async {
    /* content_type 1-Reels ,2-Story */
    SuccessModel addViewModel;
    String apiname = "add_view";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'content_type': contenttype,
        'content_id': contentid,
        "duration": duration,
        if (musicId != null && musicId.isNotEmpty) "music_id": musicId,
        if (musicId != null && musicId.isNotEmpty) "music_start_ms": musicStartMs,
        if (musicId != null && musicId.isNotEmpty) "music_end_ms": musicEndMs,
      }),
    );
    addViewModel = SuccessModel.fromJson(response.data);
    return addViewModel;
  }

  Future<SuccessModel> videoDuration(
    dynamic reelId,
    type,
    watchTime,
    totalDuration,
  ) async {
    /* 1-Reel, 2- Ad */
    SuccessModel addViewModel;
    String apiname = "add_duration";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'content_id': reelId,
        "type": type,
        'watch_time': watchTime,
        "total_duration": totalDuration,
      }),
    );
    addViewModel = SuccessModel.fromJson(response.data);
    return addViewModel;
  }

  Future<SuccessModel> addRemoveLikeDislike(
    dynamic contentType,
    contentId,
  ) async {
    SuccessModel addRemoveLikeDislikeModel;
    String apiname = "add_remove_like_dislike";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'content_type': contentType,
        'content_id': contentId,
      }),
    );
    addRemoveLikeDislikeModel = SuccessModel.fromJson(response.data);
    return addRemoveLikeDislikeModel;
  }

  Future<AddCommentModel> addcomment(
    dynamic contentId,
    comment,
    commentId,
    contentType,
  ) async {
    AddCommentModel addCommentModel;
    String apiname = "add_comment";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'content_id': contentId,
        'comment': comment,
        "comment_id": commentId,
        "content_type": contentType,
      }),
    );
    addCommentModel = AddCommentModel.fromJson(response.data);
    return addCommentModel;
  }

  Future<SuccessModel> editComment(dynamic comment, commentId) async {
    SuccessModel addCommentModel;
    String apiname = "edit_comment";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'comment': comment,
        "comment_id": commentId,
      }),
    );
    addCommentModel = SuccessModel.fromJson(response.data);
    return addCommentModel;
  }

  Future<SuccessModel> deleteComment(dynamic commentid) async {
    SuccessModel deleteCommentModel;
    String apiname = "delete_comment";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({'comment_id': commentid}),
    );
    deleteCommentModel = SuccessModel.fromJson(response.data);
    return deleteCommentModel;
  }

  Future<CommentModel> getcomment(dynamic videoid, contentType, pageNo) async {
    CommentModel getcommentModel;
    String apiname = "get_comment";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'content_id': videoid,
        "content_type": contentType,
        'page_no': pageNo,
      }),
    );
    getcommentModel = CommentModel.fromJson(response.data);
    return getcommentModel;
  }

  Future<CommentModel> replayComment(dynamic commentid, pageNo) async {
    CommentModel replayCommentModel;
    String apiname = "get_reply_comment";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({'comment_id': commentid, 'page_no': pageNo}),
    );
    replayCommentModel = CommentModel.fromJson(response.data);
    return replayCommentModel;
  }

  Future<BaseModel> deleteStory(String storyId) async {
    String apiname = "delete_story";
    FormData formData = FormData.fromMap({
      'user_id': Constant.userID ?? "",
      'story_id': storyId,
    });
    Response response = await dio.post('$baseurl$apiname', data: formData);
    return BaseModel.fromJson(response.data);
  }

  Future<StoryModel> getSingleStory(String storyId) async {
    String apiname = "get_single_story";

    final response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID ?? "0",
        'story_id': storyId,
      }),
    );
    return StoryModel.fromJson(response.data);
  }

  Future<StoryModel> storyResponse(dynamic pageNo) async {
    StoryModel replayCommentModel;
    String apiname = "get_story";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'page_no': pageNo,
      }),
    );
    replayCommentModel = StoryModel.fromJson(response.data);
    return replayCommentModel;
  }

  Future<SuccessModel> addBookmark(dynamic contentType, contentId) async {
    SuccessModel replayCommentModel;
    String apiname = "add_remove_bookmark";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'content_type': contentType,
        "content_id": contentId,
      }),
    );
    replayCommentModel = SuccessModel.fromJson(response.data);
    return replayCommentModel;
  }

  /* Delete Account user*/
  Future<SuccessModel> deleteAccountResponse() async {
    SuccessModel bookingModel;
    String apiName = "delete_user";
    Response response = await dio.post(
      '$baseurl$apiName',
      data: FormData.fromMap({
        "user_id": (Constant.userID == null) ? 0 : Constant.userID,
      }),
    );
    // Check the type of response.data
    final data = response.data is String
        ? jsonDecode(response.data)
        : response.data;
    bookingModel = SuccessModel.fromJson((data));
    return bookingModel;
  }

  /* Feed  api started */
  Future<SuccessModel> feedLikeUnlike(dynamic feedId, contentType) async {
    SuccessModel replayCommentModel;
    String apiname = "like_unlike_feed";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        "content_id": feedId,
        "content_type": contentType,
      }),
    );
    replayCommentModel = SuccessModel.fromJson(response.data);
    return replayCommentModel;
  }

  Future<AddCommentModel> addFeedComment(
    dynamic contentType,
    contentId,
    comment,
    commentId,
  ) async {
    AddCommentModel addCommentModel;
    String apiname = "add_feed_comment";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'content_type': contentType,
        "content_id": contentId,
        'comment': comment,
        "comment_id": commentId,
      }),
    );
    addCommentModel = AddCommentModel.fromJson(response.data);
    return addCommentModel;
  }

  Future<SuccessModel> editFeedComment(dynamic comment, commentId) async {
    SuccessModel addCommentModel;
    String apiname = "edit_feed_comment";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'comment': comment,
        "comment_id": commentId,
      }),
    );
    addCommentModel = SuccessModel.fromJson(response.data);
    return addCommentModel;
  }

  Future<SuccessModel> deleteFeedComment(dynamic commentid) async {
    SuccessModel deleteCommentModel;
    String apiname = "delete_feed_comment";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({'comment_id': commentid}),
    );
    deleteCommentModel = SuccessModel.fromJson(response.data);
    return deleteCommentModel;
  }

  Future<CommentModel> getFeedComment(
    dynamic feedId,
    contentType,
    pageNo,
  ) async {
    CommentModel getcommentModel;
    String apiname = "get_feed_comment";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'content_id': feedId,
        "content_type": contentType,
        'page_no': pageNo,
      }),
    );
    getcommentModel = CommentModel.fromJson(response.data);
    return getcommentModel;
  }

  Future<CommentModel> replayFeedComment(dynamic commentid, pageNo) async {
    CommentModel replayCommentModel;
    String apiname = "get_feed_reply_comment";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({'comment_id': commentid, 'page_no': pageNo}),
    );
    replayCommentModel = CommentModel.fromJson(response.data);
    return replayCommentModel;
  }

  /* Upload Story data started */
  Future<SuccessModel> uploadStoryResponse(
    dynamic description,
    content,
    contentType, {
    String duration = "5",
    String? musicId,
    int musicStartMs = 0,
    int musicEndMs = 0,
  }) async {
    SuccessModel addCommentModel;
    String apiname = "upload_story";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'description': description,
        "content": await MultipartFile.fromFile(
          content.path,
          filename: path.basename(content.path),
        ),
        "content_type": contentType,
        "duration": duration,
        if (musicId != null && musicId.isNotEmpty) "music_id": musicId,
        if (musicId != null && musicId.isNotEmpty) "music_start_ms": musicStartMs,
        if (musicId != null && musicId.isNotEmpty) "music_end_ms": musicEndMs,
      }),
    );
    addCommentModel = SuccessModel.fromJson(response.data);
    return addCommentModel;
  }

  /* Feed  api END */

  /* User conetent Data Api */
  Future<ShortModel> userReelListResponse(dynamic userId, pageNo) async {
    ShortModel replayCommentModel;
    String apiname = "get_user_reels";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({'user_id': userId, 'page_no': pageNo}),
    );
    replayCommentModel = ShortModel.fromJson(response.data);
    return replayCommentModel;
  }

  Future<FeedModel> userFeedResponse(dynamic userId, pageNo) async {
    FeedModel replayCommentModel;
    String apiname = "get_user_feed";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({'user_id': userId, 'page_no': pageNo}),
    );
    replayCommentModel = FeedModel.fromJson(response.data);
    return replayCommentModel;
  }

  /// Returns only 16:9 video posts published by a specific profile user.
  /// The backend video module uses the existing get_user_feed endpoint with
  /// content_type=video, so the main Videos page remains untouched.
  Future<FeedModel> userVideoResponse(dynamic userId, dynamic pageNo) async {
    final response = await dio.post(
      '${baseurl}get_user_feed',
      data: FormData.fromMap({
        'user_id': userId,
        'page_no': pageNo,
        'content_type': 'video',
      }),
    );
    return FeedModel.fromJson(response.data);
  }

  Future<SuccessModel> userFeedDeletResponse(dynamic feedId) async {
    SuccessModel replayCommentModel;
    String apiname = "delete_feed";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({'feed_id': feedId}),
    );
    replayCommentModel = SuccessModel.fromJson(response.data);
    return replayCommentModel;
  }

  /* Feed upload api */
  Future<PostContentUploadModel> feedContentResponse(
    dynamic contentType,
    image,
    video,
  ) async {
    PostContentUploadModel replayCommentModel;
    String apiname = "feed_content_upload";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'content_type': contentType,
        "image": image.path != ""
            ? await MultipartFile.fromFile(
                image.path,
                filename: path.basename(image.path),
              )
            : "",
        "video": video.path != ""
            ? await MultipartFile.fromFile(
                video.path,
                filename: path.basename(video.path),
              )
            : "",
      }),
    );
    replayCommentModel = PostContentUploadModel.fromJson(response.data);
    return replayCommentModel;
  }

  Future<UploadVideoModel> fetchReelById(String reelId) async {
    FormData formData = FormData.fromMap({
      'reel_id': reelId,
      'user_id': Constant.userID ?? "",
    });

    final String apiName = "get_reel_by_id";

    Response response = await dio.post('$baseurl$apiName', data: formData);
    return UploadVideoModel.fromJson(response.data);
  }

  Future<List<Map<String, dynamic>>> searchUsers(
    String query,
    int limit,
  ) async {
    final String apiName = "search_users";

    final response = await dio.post(
      '$baseurl$apiName',
      data: {'query': query, 'limit': limit},
    );
    if (response.data['status'] == 200) {
      return List<Map<String, dynamic>>.from(response.data['result']);
    }
    return [];
  }

  Future<SuccessModel> updateReel({
    required String reelId,
    required String title,
    required File? portraitImg,
    required String? videoFileName,
    required String? musicId,
    required int isLike,
    required int isComment,
    required int isDownload,
    required int isSubscription,
    required int isSchedule,
    required String? scheduleAt,
    required String address,
    required String area,
    required String city,
    required String state,
    required String country,
    required String pincode,
    required String latitude,
    required String longitude,
    String? collaborators,
  }) async {
    Map<String, dynamic> data = {
      'reel_id': reelId,
      'user_id': Constant.userID,
      'title': title,
      'is_like': isLike,
      'is_comment': isComment,
      'is_download': isDownload,
      'is_subscription': isSubscription,
      if (musicId != null && musicId.isNotEmpty) 'music_id': musicId,
      'is_schedule': isSchedule,
      'address': address,
      'area': area,
      'city': city,
      'state': state,
      'country': country,
      'pincode': pincode,
      'latitude': latitude,
      'longitude': longitude,
      'collaborators': collaborators,
    };
    if (musicId != null) data['music_id'] = musicId;
    if (videoFileName != null) data['video'] = videoFileName;
    if (scheduleAt != null && isSchedule == 1) data['schedule_at'] = scheduleAt;

    FormData formData = FormData.fromMap(data);
    if (portraitImg != null) {
      formData.files.add(
        MapEntry(
          'portrait_img',
          await MultipartFile.fromFile(portraitImg.path),
        ),
      );
    }

    final String apiName = "update_reel";
    Response response = await dio.post('$baseurl$apiName', data: formData);
    return SuccessModel.fromJson(response.data);
  }

  Future<SuccessModel> deleteReel(String reelId) async {
    FormData formData = FormData.fromMap({
      'user_id': Constant.userID,
      'reel_id': reelId,
    });
    final String apiName = "delete_reel";

    Response response = await dio.post('$baseurl$apiName', data: formData);
    return SuccessModel.fromJson(response.data);
  }

  /* Video Upload chunk file  */
  Future<UploadVideoModel> uploadVideoChunk(
    dynamic video,
    chunkIndex,
    totalChunks,
    originalFileName,
    file,
    directory,
  ) async {
    UploadVideoModel successModel;
    String uploadVideo = "upload_reels";
    Response response = await dio.post(
      '$baseurl$uploadVideo',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        "video": video,
        "chunk_index": chunkIndex,
        "total_chunks": totalChunks,
        "original_file_name": originalFileName,
        "file": await MultipartFile.fromFile(
          file.path,
          filename: "${originalFileName}_chunk_$chunkIndex",
        ),
        "directory": directory,
      }),
    );

    successModel = UploadVideoModel.fromJson(response.data);
    return successModel;
  }

  Future<SuccessModel> uploadReel(
    dynamic title,
    File? portraitImage,
    video,
    musicId,
    isSchedule,
    scheduleAt,
    address,
    area,
    city,
    state,
    country,
    pincode,
    latitude,
    longitude,
    isLike,
    isComment,
    isSubscription,
    isDownload,
    String collaborators,
  ) async {
    SuccessModel successModel;
    String uploadVideo = "upload_reels";
    Response response = await dio.post(
      '$baseurl$uploadVideo',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'title': title,
        "portrait_img": (portraitImage != null && portraitImage.path != "")
            ? await MultipartFile.fromFile(
                portraitImage.path,
                filename: path.basename(portraitImage.path),
              )
            : "",
        "video": video,
        "music_id": musicId,
        "is_schedule": isSchedule,
        "schedule_at": scheduleAt,
        'address': address,
        "area": area,
        "city": city,
        'state': state,
        "country": country,
        'pincode': pincode,
        "latitude": latitude,
        'longitude': longitude,
        "is_like": isLike,
        "is_comment": isComment,
        'is_subscription': isSubscription,
        "is_download": isDownload,
        'collaborators': collaborators,
      }),
    );

    successModel = SuccessModel.fromJson(response.data);
    return successModel;
  }

  Future<SuccessModel> uploadFeedResponse(
    dynamic description,
    isLike,
    isComment,
    postContent,
    address,
    area,
    city,
    state,
    country,
    pincode,
    latitude,
    longitude,
    isSubscription,
    String collaborators,
    String? musicId,
    int musicStartMs,
    int musicEndMs,
  ) async {
    SuccessModel replayCommentModel;
    String apiname = "upload_feed";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? 0 : Constant.userID,
        'description': description,
        "is_like": isLike,
        "is_comment": isComment,
        "post_content": postContent,
        'address': address,
        "area": area,
        "city": city,
        'state': state,
        "country": country,
        'pincode': pincode,
        "latitude": latitude,
        'longitude': longitude,
        'is_subscription': isSubscription,
        'collaborators': collaborators,
        if (musicId != null && musicId.isNotEmpty) 'music_id': musicId,
        if (musicId != null && musicId.isNotEmpty) 'music_start_ms': musicStartMs,
        if (musicId != null && musicId.isNotEmpty) 'music_end_ms': musicEndMs,
      }),
    );
    replayCommentModel = SuccessModel.fromJson(response.data);
    return replayCommentModel;
  }

  Future<SuccessModel> updateFeed(
    String feedId,
    String description,
    int isLike,
    int isComment,
    String feedContentJson,
    String address,
    String area,
    String city,
    String state,
    String country,
    String pincode,
    String latitude,
    String longitude,
    String isSubscription,
    String collaborators,
    String? musicId,
    int musicStartMs,
    int musicEndMs,
  ) async {
    FormData formData = FormData.fromMap({
      'user_id': Constant.userID ?? "",
      'feed_id': feedId,
      'description': description,
      'feed_content': feedContentJson,
      'is_like': isLike,
      'is_comment': isComment,
      'is_subscription': isSubscription,
      'address': address,
      'area': area,
      'city': city,
      'state': state,
      'country': country,
      'pincode': pincode,
      'latitude': latitude,
      'longitude': longitude,
      'collaborators': collaborators,
      if (musicId != null && musicId.isNotEmpty) 'music_id': musicId,
    });
    String apiname = "update_feed";

    Response response = await dio.post('$baseurl$apiname', data: formData);
    return SuccessModel.fromJson(response.data);
  }

  /* User Content api data END */

  /* Bookmark conetnt */

  Future bookmarkContentResponse(dynamic contentType, pageNo) async {
    FeedModel feedModel;
    ShortModel shortModel;
    AdsBookmarkModel adsBookmarkModel;
    String apiname = "get_bookmark_list";
    Response response;
    if (contentType == "1") {
      response = await dio.post(
        '$baseurl$apiname',
        data: FormData.fromMap({
          'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
          'content_type': contentType,
          "page_no": pageNo,
        }),
      );
      feedModel = FeedModel.fromJson(response.data);
      return feedModel;
    } else if (contentType == "2" || contentType == "4") {
      response = await dio.post(
        '$baseurl$apiname',
        data: FormData.fromMap({
          'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
          'content_type': contentType,
          "page_no": pageNo,
        }),
      );
      shortModel = ShortModel.fromJson(response.data);
      return shortModel;
    } else {
      response = await dio.post(
        '$baseurl$apiname',
        data: FormData.fromMap({
          'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
          'content_type': contentType,
          "page_no": pageNo,
        }),
      );
      adsBookmarkModel = AdsBookmarkModel.fromJson(response.data);
      return adsBookmarkModel;
    }
  }

  /* Bookmark content END */
  /* Block user list and add api started */
  Future<SuccessModel> addBlockuserResponse(dynamic blockUserId) async {
    SuccessModel replayCommentModel;
    String apiname = "add_remove_block_user";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? 0 : Constant.userID,
        'block_user_id': blockUserId,
      }),
    );
    replayCommentModel = SuccessModel.fromJson(response.data);
    return replayCommentModel;
  }

  Future<UserBlockModel> getBlockuserResponse(dynamic pageNo) async {
    UserBlockModel replayCommentModel;
    String apiname = "get_block_user_list";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? 0 : Constant.userID,
        'page_no': pageNo,
      }),
    );
    replayCommentModel = UserBlockModel.fromJson(response.data);
    return replayCommentModel;
  }

  Future<UserListModel> suggestionUserList(dynamic removeUserId, pageNo) async {
    UserListModel removesearchhistoryModel;
    String apiname = "get_suggestion_list";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? 0 : Constant.userID,
        "remove_user_id": removeUserId,
        'page_no': pageNo,
      }),
    );
    removesearchhistoryModel = UserListModel.fromJson(response.data);
    return removesearchhistoryModel;
  }

  Future<FeedContentModel> userFeedContent(dynamic pageNo) async {
    FeedContentModel removesearchhistoryModel;
    String apiname = "get_user_feed_content";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? 0 : Constant.userID,
        'page_no': pageNo,
      }),
    );
    removesearchhistoryModel = FeedContentModel.fromJson(response.data);
    return removesearchhistoryModel;
  }

  Future<SuccessModel> addUpdateHighLight(
    dynamic contentId,
    title, {
    highlightId,
  }) async {
    SuccessModel removesearchhistoryModel;
    String apiname = "add_update_highlight";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? 0 : Constant.userID,
        'content_id': contentId,
        "title": title,
        "highlight_id": highlightId,
      }),
    );
    removesearchhistoryModel = SuccessModel.fromJson(response.data);
    return removesearchhistoryModel;
  }

  Future<UserHighlightContentModel> userHighlightContent(String userId) async {
    UserHighlightContentModel removesearchhistoryModel;
    String apiname = "get_user_highlight";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({'user_id': userId}),
    );
    removesearchhistoryModel = UserHighlightContentModel.fromJson(
      response.data,
    );
    return removesearchhistoryModel;
  }

  Future<SuccessModel> removeUserHighlightContent(
    String highlightId,
    contentId,
  ) async {
    SuccessModel removesearchhistoryModel;
    String apiname = "remove_highlight";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? 0 : Constant.userID,
        "highlight_id": highlightId,
        "content_id": contentId,
      }),
    );
    removesearchhistoryModel = SuccessModel.fromJson(response.data);
    return removesearchhistoryModel;
  }

  Future<SuccessModel> shareContentResponse(
    String toUserId,
    contentType,
    contentId,
  ) async {
    SuccessModel removesearchhistoryModel;
    String apiname = "content_share";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? 0 : Constant.userID,
        "to_user_id": toUserId,
        "content_type": contentType,
        "content_id": contentId,
      }),
    );
    removesearchhistoryModel = SuccessModel.fromJson(response.data);
    return removesearchhistoryModel;
  }
  /* music data */

  Future<MusicModel> musicResponse(int pageNo) async {
    MusicModel removesearchhistoryModel;
    String apiname = "get_music";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({"page_no": pageNo}),
    );
    removesearchhistoryModel = MusicModel.fromJson(response.data);
    return removesearchhistoryModel;
  }

  Future<ShortModel> musicByReelResponse(String musicId, int pageNo) async {
    ShortModel removesearchhistoryModel;
    String apiname = "get_reels_by_music";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({"music_id": musicId, "page_no": pageNo}),
    );
    removesearchhistoryModel = ShortModel.fromJson(response.data);
    return removesearchhistoryModel;
  }

  Future<UserAdsModel> userAdsResponse(dynamic userId, pageNo) async {
    UserAdsModel searchvideohistoryModel;
    String apiname = "get_user_ads";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({'user_id': userId, "page_no": pageNo}),
    );
    searchvideohistoryModel = UserAdsModel.fromJson(response.data);
    return searchvideohistoryModel;
  }

  /* Follow Following list api */
  Future<UserListModel> followListResponse(dynamic userId, pageNo) async {
    UserListModel addcontenttoHistoryModel;
    String apiname = "get_follower_list";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({'user_id': userId, "page_no": pageNo}),
    );
    addcontenttoHistoryModel = UserListModel.fromJson(response.data);
    return addcontenttoHistoryModel;
  }

  Future<UserListModel> followingListResponse(dynamic userId, pageNo) async {
    UserListModel addcontenttoHistoryModel;
    String apiname = "get_following_list";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({'user_id': userId, "page_no": pageNo}),
    );
    addcontenttoHistoryModel = UserListModel.fromJson(response.data);
    return addcontenttoHistoryModel;
  }

  /* END */

  Future<SuccessModel> addTransaction(
    dynamic price,
    discription,
    packageid,
    transactionId,
  ) async {
    SuccessModel successModel;
    String apiname = "add_transaction";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'price': price,
        'description': discription,
        'package_id': packageid,
        "transaction_id": transactionId,
      }),
    );
    successModel = SuccessModel.fromJson(response.data);
    return successModel;
  }

  /* Coin transaction data */
  Future<SuccessModel> addCoinTransaction(
    dynamic coin,
    price,
    discription,
    packageid,
    transactionId,
  ) async {
    SuccessModel successModel;
    String apiname = "add_coin_transaction";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        "coin": coin,
        'price': price,
        'description': discription,
        'package_id': packageid,
        "transaction_id": transactionId,
      }),
    );
    successModel = SuccessModel.fromJson(response.data);
    return successModel;
  }

  /* Transaction list data */
  Future<TransactionListModel> transcationResponse(dynamic pageNo) async {
    TransactionListModel withdrawalrequestModel;
    String apiname = "get_transaction_list";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'page_no': pageNo,
      }),
    );
    withdrawalrequestModel = TransactionListModel.fromJson(response.data);
    return withdrawalrequestModel;
  }

  /* Coin Transaction list data */
  Future<CoinTransactionListModel> coinTranscationResponse(
    dynamic pageNo,
  ) async {
    CoinTransactionListModel withdrawalrequestModel;
    String apiname = "get_coin_transaction_list";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'page_no': pageNo,
      }),
    );
    withdrawalrequestModel = CoinTransactionListModel.fromJson(response.data);
    return withdrawalrequestModel;
  }

  /* Coin Package */
  Future<CoinPackageModel> coinPackageResponse() async {
    CoinPackageModel withdrawalrequestModel;
    String apiname = "get_coin_package";
    Response response = await dio.post('$baseurl$apiname');
    withdrawalrequestModel = CoinPackageModel.fromJson(response.data);
    return withdrawalrequestModel;
  }

  /* Search and  */
  /* Hastage Data show */
  Future<HasTagModel> hastageResponse() async {
    HasTagModel withdrawalrequestModel;
    String apiname = "get_used_hashtag";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
      }),
    );
    withdrawalrequestModel = HasTagModel.fromJson(response.data);
    return withdrawalrequestModel;
  }

  Future<ShortModel> hastageReelResponse(dynamic hashtagId, pageNo) async {
    ShortModel withdrawalrequestModel;
    String apiname = "get_reels_by_hashtag";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        "hashtag_id": hashtagId,
        "page_no": pageNo,
      }),
    );
    withdrawalrequestModel = ShortModel.fromJson(response.data);
    return withdrawalrequestModel;
  }

  Future<SearchModel> searchReelResponse(dynamic name, type, pageNo) async {
    SearchModel withdrawalrequestModel;
    String apiname = "search_reels";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({"name": name, "type": type, "page_no": pageNo}),
    );
    withdrawalrequestModel = SearchModel.fromJson(response.data);
    return withdrawalrequestModel;
  }

  Future<SuccessModel> buyGift(
    dynamic giftId,
    coin,
    toUserId,
    contentType,
    contentId,
  ) async {
    SuccessModel withdrawalrequestModel;
    String apiname = "buy_gift";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'gift_id': giftId,
        "coin": coin,
        "to_user_id": toUserId,
        "content_type": contentType,
        "content_id": contentId,
      }),
    );
    withdrawalrequestModel = SuccessModel.fromJson(response.data);
    return withdrawalrequestModel;
  }

  Future<SuccessModel> addReelReport(
    dynamic reportUserId,
    reelsId,
    message,
  ) async {
    SuccessModel withdrawalrequestModel;
    String apiname = "add_reels_report";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'report_user_id': reportUserId,
        "reels_id": reelsId,
        "message": message,
      }),
    );
    withdrawalrequestModel = SuccessModel.fromJson(response.data);
    return withdrawalrequestModel;
  }

  Future<SuccessModel> addFeedReport(
    dynamic reportUserId,
    feedId,
    message,
  ) async {
    SuccessModel withdrawalrequestModel;
    String apiname = "add_feed_report";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'report_user_id': reportUserId,
        "feed_id": feedId,
        "message": message,
      }),
    );
    withdrawalrequestModel = SuccessModel.fromJson(response.data);
    return withdrawalrequestModel;
  }

  Future<UserReportModel> userReportResponse(dynamic type, pageNo) async {
    /* 1-Feed ,2-Reels */
    UserReportModel withdrawalrequestModel;
    String apiname = "get_report_list";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'type': type,
        'page_no': pageNo,
      }),
    );
    withdrawalrequestModel = UserReportModel.fromJson(response.data);
    return withdrawalrequestModel;
  }

  /* END */
  Future<PaymentOptionModel> getPaymentOption() async {
    PaymentOptionModel paymentOptionModel;
    String apiname = "get_payment_option";
    Response response = await dio.post('$baseurl$apiname');
    paymentOptionModel = PaymentOptionModel.fromJson(response.data);
    return paymentOptionModel;
  }

  Future<GetNotificationModel> notification(dynamic pageNo) async {
    GetNotificationModel getNotificationModel;
    String apiname = "get_notification";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'page_no': pageNo,
      }),
    );

    getNotificationModel = GetNotificationModel.fromJson(response.data);
    return getNotificationModel;
  }

  Future<SuccessModel> readNotification(dynamic notificationId) async {
    SuccessModel successModel;
    String apiname = "read_notification";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'notification_id': notificationId,
      }),
    );
    successModel = SuccessModel.fromJson(response.data);
    return successModel;
  }

  Future<WithdrawalrequestModel> withdrawalRequestList(dynamic pageNo) async {
    WithdrawalrequestModel withdrawalrequestModel;
    String apiname = "get_withdrawal_request_list";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'page_no': pageNo,
      }),
    );
    withdrawalrequestModel = WithdrawalrequestModel.fromJson(response.data);
    return withdrawalrequestModel;
  }

  /* ************************* Live Streaming & Gift APIs START ************************* */
  Future<LiveUserListModel> listOfLiveUsers(dynamic pageNo) async {
    LiveUserListModel liveStreamModel;
    String apiname = "list_of_live_users";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: {
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'page_no': pageNo,
      },
    );
    liveStreamModel = LiveUserListModel.fromJson(response.data);
    return liveStreamModel;
  }

  Future<FetchGiftModel> getGift(dynamic pageNo) async {
    FetchGiftModel fetchGiftModel;
    String apiname = "get_gift";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: {
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'page_no': pageNo,
      },
    );
    fetchGiftModel = FetchGiftModel.fromJson(response.data);
    return fetchGiftModel;
  }

  Future<UserGiftModel> getUserGift(dynamic userId, pageNo) async {
    UserGiftModel fetchGiftModel;
    String apiname = "get_user_gift";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: {'user_id': userId, 'page_no': pageNo},
    );
    fetchGiftModel = UserGiftModel.fromJson(response.data);
    return fetchGiftModel;
  }

  /* ************************* Live Streaming & Gift APIs START ************************* */
  Future<SuccessModel> withdrawalRequest(
    dynamic amount,
    paymentType,
    paymentDetail,
  ) async {
    SuccessModel successModel;
    String apiname = "withdrawal_request";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'amount': amount,
        'payment_type': paymentType,
        'payment_detail': paymentDetail,
      }),
    );
    successModel = SuccessModel.fromJson(response.data);
    return successModel;
  }

  /* **************************** Feed Api ************************************** */

  Future<FeedModel> getFeedPost(dynamic pageNo) async {
    FeedModel postModel;
    String apiname = "get_feed";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'page_no': pageNo,
        'content_type': 'image',
      }),
    );
    postModel = FeedModel.fromJson(response.data);
    return postModel;
  }

  Future<FeedModel> getVideoFeed(dynamic pageNo) async {
    final response = await dio.post(
      '${baseurl}get_feed',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'page_no': pageNo,
        'content_type': 'video',
      }),
    );
    return FeedModel.fromJson(response.data);
  }

  Future<FeedModel> feedDetailsResponse(dynamic feedId) async {
    FeedModel postModel;
    String apiname = "get_feed_detail";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'feed_id': feedId,
      }),
    );
    postModel = FeedModel.fromJson(response.data);
    return postModel;
  }
  /* **************************** Feed Api ************************************** */

  Future<SuccessModel> enableDisableSubscriptionResponse(
    dynamic subPrice,
    subDescription,
    isSubscription,
  ) async {
    SuccessModel postModel;
    String apiname = "enable_disable_subscription";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'sub_price': subPrice,
        "sub_description": subDescription,
        "is_subscription": isSubscription,
      }),
    );
    postModel = SuccessModel.fromJson(response.data);
    return postModel;
  }

  Future<SuccessModel> buySubscriptionResponse(
    dynamic subUserId,
    transactionId,
  ) async {
    SuccessModel postModel;
    String apiname = "buy_subscription";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'sub_user_id': subUserId,
        "transaction_id": transactionId,
      }),
    );
    postModel = SuccessModel.fromJson(response.data);
    return postModel;
  }

  Future<ShortModel> subscriptionReelResponse(
    dynamic subUserId,
    dynamic pageNo,
  ) async {
    ShortModel postModel;
    String apiname = "get_subscription_reels";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'sub_user_id': subUserId,
        'page_no': pageNo,
      }),
    );
    postModel = ShortModel.fromJson(response.data);
    return postModel;
  }

  Future<FeedModel> subscriptionFeedResponse(
    dynamic subUserId,
    dynamic pageNo,
  ) async {
    FeedModel postModel;
    String apiname = "get_subscription_feed";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'sub_user_id': subUserId,
        'page_no': pageNo,
      }),
    );
    postModel = FeedModel.fromJson(response.data);
    return postModel;
  }

  Future<SubscribeUserListModel> subscriptionUserListResponse(
    dynamic pageNo,
  ) async {
    SubscribeUserListModel postModel;
    String apiname = "get_subscribed_users";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'page_no': pageNo,
      }),
    );
    postModel = SubscribeUserListModel.fromJson(response.data);
    return postModel;
  }

  Future<VideoChallengeModel> challengeVideoResponse(dynamic pageNo) async {
    VideoChallengeModel postModel;
    String apiname = "get_challenges";
    Response response = await dio.post(
      '$baseurl$apiname',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'page_no': pageNo,
      }),
    );
    postModel = VideoChallengeModel.fromJson(response.data);
    return postModel;
  }

  /* Video Upload chunk file  */
  Future<UploadVideoModel> participateVideoChunk(
    dynamic chunkIndex,
    totalChunks,
    file,
    directory,
  ) async {
    UploadVideoModel successModel;
    String uploadVideo = "participate_challenge";
    Response response = await dio.post(
      '$baseurl$uploadVideo',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        "chunk_index": chunkIndex,
        "total_chunks": totalChunks,
        "file": await MultipartFile.fromFile(
          file.path,
          filename: "${file}_chunk_$chunkIndex",
        ),
        "directory": directory,
      }),
    );

    successModel = UploadVideoModel.fromJson(response.data);
    return successModel;
  }

  Future<SuccessModel> participateVideo(
    dynamic challengeId,
    video,
    image,
  ) async {
    SuccessModel successModel;
    String uploadVideo = "participate_challenge";
    Response response = await dio.post(
      '$baseurl$uploadVideo',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'challenge_id': challengeId,
        "video": video,
        "image": await MultipartFile.fromFile(
          image.path,
          filename: path.basename(image.path),
        ),
      }),
    );

    successModel = SuccessModel.fromJson(response.data);
    return successModel;
  }

  Future<ChallengeParticipantsModel> participateChallengeList(
    dynamic challengeId,
    pageNo,
  ) async {
    ChallengeParticipantsModel successModel;
    String uploadVideo = "get_challenge_participants";
    Response response = await dio.post(
      '$baseurl$uploadVideo',
      data: FormData.fromMap({
        'user_id': Constant.userID == null ? "0" : (Constant.userID ?? ""),
        'challenge_id': challengeId,
        "page_no": pageNo,
      }),
    );

    successModel = ChallengeParticipantsModel.fromJson(response.data);
    return successModel;
  }
}

Future<void> reelDownload(
  BuildContext context, {
  required dynamic reelListData,
}) async {
  final reelDetails = reelListData;
  final downloadProvider = Provider.of<ShowDownloadProvider>(
    context,
    listen: false,
  );
  downloadProvider.setCurrentDownload(reelDetails?.id ?? 0);

  final int notifId = DateTime.now().millisecondsSinceEpoch.remainder(1000000);
  try {
    await PushNotificationService.showProgress(
      notifId,
      'Download started',
      'Downloading video',
      0,
    );
  } catch (_) {}

  final Dio dio = ApiClient.instance.dio;
  final Box<DownloadItem> downloadBox = Hive.box<DownloadItem>(
    '${Constant.hiveDownloadBox}_${Constant.userID}',
  );

  final localPath = await Utils.prepareSaveDir();
  final safeTitle = (reelDetails?.title ?? 'SYF_Plus_Video')
      .toString()
      .replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_');
  final stamp = DateTime.now().millisecondsSinceEpoch;
  final rawFile = File(path.join(localPath, '${safeTitle}_${stamp}_raw.mp4'));
  final finalFile = File(path.join(localPath, '${safeTitle}_${stamp}_SYF_Plus.mp4'));
  final portraitFile = File(path.join(localPath, 'port_$stamp.png'));
  final userImageFile = File(path.join(localPath, 'user_$stamp.png'));

  try {
    if (!context.mounted) return;
    Utils.displaySuccessMotionToast(context, 'info', 'Download started', false);

    final portraitUrl = (reelDetails?.portraitImg ?? '').toString();
    final userImageUrl = (reelDetails?.userImage ?? '').toString();
    if (portraitUrl.isNotEmpty) {
      await dio.download(portraitUrl, portraitFile.path);
    }
    if (userImageUrl.isNotEmpty) {
      await dio.download(userImageUrl, userImageFile.path);
    }

    int lastNotifProgress = -1;
    await dio.download(
      (reelDetails?.content ?? '').toString(),
      rawFile.path,
      onReceiveProgress: (received, total) async {
        if (total <= 0) return;
        final progress = ((received / total) * 75).round();
        downloadProvider.setDownloadProgress(progress, reelDetails?.id ?? 0);
        if (progress != lastNotifProgress && progress % 5 == 0) {
          lastNotifProgress = progress;
          try {
            await PushNotificationService.showProgress(
              notifId,
              'Downloading...',
              '$progress% completed',
              progress,
            );
          } catch (_) {}
        }
      },
    );

    downloadProvider.setDownloadProgress(80, reelDetails?.id ?? 0);
    try {
      await PushNotificationService.showProgress(
        notifId,
        'Adding SYF Plus branding',
        'Applying watermark and ending animation',
        80,
      );
    } catch (_) {}

    await SyfVideoDownloadProcessor.process(
      source: rawFile,
      output: finalFile,
      userName: (reelDetails?.userName ?? '').toString(),
      userImagePath: await userImageFile.exists() ? userImageFile.path : null,
    );

    downloadProvider.setDownloadProgress(95, reelDetails?.id ?? 0);
    final savedToGallery =
        await SyfVideoDownloadProcessor.saveToDeviceGallery(finalFile);

    final item = DownloadItem(
      id: reelDetails?.id,
      title: reelDetails?.title,
      isDownload: '1',
      content: finalFile.path,
      savedDir: localPath,
      savedFile: finalFile.path,
      portraitImg: await portraitFile.exists() ? portraitFile.path : null,
      createdAt: reelDetails?.createdAt,
      totalView: reelDetails?.totalView ?? 0,
      userImage: await userImageFile.exists() ? userImageFile.path : null,
      userName: reelDetails?.userName ?? '',
      isVerified: reelDetails?.isVerified.toString() ?? '',
      address:
          '${reelDetails?.address ?? ''} ${reelDetails?.area ?? ''} ${reelDetails?.city ?? ''} ${reelDetails?.state ?? ''} ${reelDetails?.country ?? ''} ${reelDetails?.pincode ?? ''}',
    );
    await downloadBox.add(item);

    if (await rawFile.exists()) await rawFile.delete();
    downloadProvider.setDownloadProgress(-1, 0);
    downloadProvider.setCurrentDownload(null);
    downloadProvider.setLoading(false);

    await PushNotificationService.showCompleted(
      notifId,
      'Download completed',
      savedToGallery
          ? 'Video saved to your device gallery'
          : 'Video saved inside SYF Plus downloads',
      tabIndex: 1,
    );
    if (!context.mounted) return;
    Utils.displaySuccessMotionToast(
      context,
      'success',
      savedToGallery
          ? 'Video saved to your device'
          : 'Video saved in SYF Plus downloads',
      false,
    );
  } catch (e) {
    downloadProvider.setDownloadProgress(-1, 0);
    downloadProvider.setCurrentDownload(null);
    downloadProvider.setLoading(false);
    try {
      if (await rawFile.exists()) await rawFile.delete();
      if (await finalFile.exists()) await finalFile.delete();
      await PushNotificationService.showFailed(
        notifId,
        'Download failed',
        'Could not prepare the video',
      );
    } catch (_) {}
    if (!context.mounted) return;
    Utils.displaySuccessMotionToast(context, 'fail', 'Download failed', false);
  }
}

extension PaidVerificationApi on ApiService {
  Future<Map<String, dynamic>> paidVerificationStatus() async {
    final response = await dio.post(
      '${baseurl}paid-verification/status',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? '0' : Constant.userID,
      }),
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> createPaidVerificationCheckout() async {
    final response = await dio.post(
      '${baseurl}paid-verification/checkout',
      data: FormData.fromMap({
        'user_id': (Constant.userID == null) ? '0' : Constant.userID,
      }),
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<Map<String, dynamic>> uploadPaidVerificationDocuments({
    required String idType,
    required File idFront,
    File? idBack,
    File? selfie,
    String? note,
  }) async {
    final data = <String, dynamic>{
      'user_id': (Constant.userID == null) ? '0' : Constant.userID,
      'id_type': idType,
      'id_front': await MultipartFile.fromFile(
        idFront.path,
        filename: path.basename(idFront.path),
      ),
      'user_note': note ?? '',
    };

    if (idBack != null) {
      data['id_back'] = await MultipartFile.fromFile(
        idBack.path,
        filename: path.basename(idBack.path),
      );
    }
    if (selfie != null) {
      data['selfie'] = await MultipartFile.fromFile(
        selfie.path,
        filename: path.basename(selfie.path),
      );
    }

    final response = await dio.post(
      '${baseurl}paid-verification/documents',
      data: FormData.fromMap(data),
    );
    return Map<String, dynamic>.from(response.data as Map);
  }
  /// Accepts or declines a feed/reel collaboration invitation.
  /// Backend endpoint contract: POST respond_collaboration_invitation
  Future<SuccessModel> respondCollaborationInvitation({
    required String invitationId,
    required bool accept,
  }) async {
    final response = await dio.post(
      '${baseurl}respond_collaboration_invitation',
      data: FormData.fromMap({
        'user_id': Constant.userID ?? '0',
        'invitation_id': invitationId,
        'action': accept ? 'accept' : 'decline',
      }),
    );
    return SuccessModel.fromJson(response.data);
  }

  /// Removes an accepted collaborator from content owned by the current user.
  Future<SuccessModel> removeContentCollaborator({
    required String contentType,
    required String contentId,
    required String collaboratorId,
  }) async {
    final response = await dio.post(
      '${baseurl}remove_content_collaborator',
      data: FormData.fromMap({
        'user_id': Constant.userID ?? '0',
        'content_type': contentType,
        'content_id': contentId,
        'collaborator_id': collaboratorId,
      }),
    );
    return SuccessModel.fromJson(response.data);
  }

}

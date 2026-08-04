import 'remittance/providers/remittance_provider.dart';
import 'dart:async';
import 'localization/localization_service.dart';
import 'dart:ui';
import 'package:fluttertoast/fluttertoast.dart';
import 'core/performance/adaptive_performance.dart';
import 'core/performance/app_resilience.dart';
import 'package:syfplus/pages/login.dart';
import 'package:syfplus/utils/constant.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:path_provider/path_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:flutter/material.dart';
import 'video/video_feed_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:app_links/app_links.dart';
import '/provider/like_unlike_provider.dart';
import '/provider/showdownloadprovider.dart';
import '/livestream/liveuserlistprovider.dart';
import '/livestream/multilivestreamprovider.dart';
import '/provider/account_privacy_provider.dart';
import '/provider/blockuserlistprovider.dart';
import '/provider/chatprovider.dart';
import '/feed/feedprovider.dart';
import '/provider/comment_provider.dart';
import '/provider/comment_replay_provider.dart';
import '/provider/followfollowinglistprovider.dart';
import '/provider/gallery_image_video_provider.dart';
import '/provider/gift_provider.dart';
import '/provider/levelsprovider.dart';
import '/provider/location_provider.dart';
import '/provider/reel_by_music_provider.dart';
import 'features/music/repository/music_provider.dart';

import '/provider/report_reason_provider.dart';
import '/provider/savepostprovider.dart';
import '/provider/shortpageprovider.dart';
import '/provider/storyprovider.dart';
import '/provider/suggestion_user_list_provider.dart';
import '/provider/tab_widget_provider.dart';
import '/provider/transactionlistprovider.dart';
import '/provider/uploadfeedprovider.dart';
import '/provider/uploadshortprovider.dart';
import '/provider/uploadstoryprovider.dart';
import '/provider/user_highlight_provider.dart';
import '/provider/userreportprovider.dart';
import '/provider/videodownloadprovider.dart';
import '/provider/notificationprovider.dart';
import '/provider/playerprovider.dart';
import '/provider/settingprovider.dart';
import '/provider/videopreviewprovider.dart';
import '/provider/walletprovider.dart';
import '/reels/createreelsprovider.dart';
import '/reels/music_bottomsheet_open_provider.dart';
import '/webservice/socketmanager.dart';
import '/firebase_options.dart';
import '/pages/splash.dart';
import '/provider/generalprovider.dart';
import '/provider/searchprovider.dart';
import '/provider/profileprovider.dart';
import '/provider/updateprofileprovider.dart';
import 'model/download_item.g.dart';
import 'pages/storyviewpage.dart';
import 'provider/bookmark_widget_provider.dart';
import 'provider/connectivity_provider.dart';
import 'provider/feed_details_provider.dart';
import 'provider/follow_unfollow_provider.dart';
import 'provider/shortprovider.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'utils/adhelper.dart';
import 'utils/utils.dart';
import 'webservice/push_notification_service.dart';
import 'package:syfplus/view/vote/provider/vote_provider.dart';
import 'features/live_backend/live_backend_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppResilience.instance.install();
  await AppLocalizationService.instance.initialize();
  await AdaptivePerformance.instance.initialize();
  PaintingBinding.instance.imageCache.maximumSize =
      AdaptivePerformance.instance.imageCacheMaximumEntries;
  PaintingBinding.instance.imageCache.maximumSizeBytes =
      AdaptivePerformance.instance.imageCacheMaximumSizeBytes;
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  /* Initialize Hive Start */
  if (!kIsWeb) {
    final appDocumentDir = await getApplicationDocumentsDirectory();
    Hive.init(appDocumentDir.path);
    Hive.registerAdapter(DownloadItemAdapter());
    await AppResilience.instance.optional<void>(
      'google-mobile-ads',
      () async => AdHelper().initGoogleMobileAds(),
    );
  }
  await AppResilience.instance.optional<void>(
    'push-notifications',
    () => PushNotificationService.init(),
  );
  /* Multilanguage Support */
  await Locales.init([
    'en',
    'hi',
    'af',
    'ar',
    'de',
    'es',
    'fr',
    'gu',
    'id',
    'nl',
    'pt',
    'sq',
    'tr',
    'vi',
    'sw',
    'rn',
  ]);

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RemittanceProvider()),
        ChangeNotifierProvider(create: (_) => GeneralProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
        ChangeNotifierProvider(create: (_) => UpdateprofileProvider()),
        ChangeNotifierProvider(create: (_) => ShortProvider()),
        ChangeNotifierProvider(create: (_) => ShortPageProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => SettingProvider()),
        ChangeNotifierProvider(create: (_) => PlayerProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => VideoDownloadProvider()),
        ChangeNotifierProvider(create: (_) => UploadFeedProvider()),
        ChangeNotifierProvider(create: (_) => LiveUserListProvider()),
        ChangeNotifierProvider(create: (_) => VideoPreviewProvider()),
        ChangeNotifierProvider(create: (_) => FeedProvider()),
        ChangeNotifierProvider(create: (_) => VideoFeedProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => SavePostProvider()),
        ChangeNotifierProvider(create: (_) => StoryProvider()),
        ChangeNotifierProvider(create: (_) => BlockUserListProvider()),
        ChangeNotifierProvider(create: (_) => UploadStoryProvider()),
        ChangeNotifierProvider(create: (_) => TransactionListProvider()),
        ChangeNotifierProvider(create: (_) => UserReportProvider()),
        ChangeNotifierProvider(create: (_) => LevelsProvider()),
        ChangeNotifierProvider(create: (_) => FollowFollowingListProvider()),
        ChangeNotifierProvider(create: (_) => MultiLiveStreamProvider()),
        ChangeNotifierProvider(create: (_) => CommentProvider()),
        ChangeNotifierProvider(create: (_) => CommentReplayProvider()),
        ChangeNotifierProvider(create: (_) => GiftProvider()),
        ChangeNotifierProvider(create: (_) => ReportReasonProvider()),
        ChangeNotifierProvider(create: (_) => TabWidgetProvider()),
        ChangeNotifierProvider(create: (_) => AccountPrivacyProvider()),
        ChangeNotifierProvider(create: (_) => GalleryImageVideoProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => SuggestionUserListProvider()),
        ChangeNotifierProvider(create: (_) => UserHighlightProvider()),
        ChangeNotifierProvider(create: (_) => ReelByMusicProvider()),
        ChangeNotifierProvider(create: (_) => MusicProvider()),
        ChangeNotifierProvider(create: (_) => UploadShortProvider()),
        ChangeNotifierProvider(create: (_) => CreateReelsProvider()),
        ChangeNotifierProvider(create: (_) => MusicBottomsheetOpenProvider()),
        ChangeNotifierProvider(create: (_) => LikeUnlikeProvider()),
        ChangeNotifierProvider(create: (_) => FeedDetailsProvider()),
        ChangeNotifierProvider(create: (_) => FollowUnfollowProvider()),
        ChangeNotifierProvider(create: (_) => BookmarkWidgetProvider()),
        ChangeNotifierProvider(create: (_) => ShowDownloadProvider()),
        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
        ChangeNotifierProvider(create: (_) => VoteProvider()),
        ChangeNotifierProvider(create: (_) => LiveBackendProvider()),
      ],
      child: SafeArea(top: false, child: const MyApp()),
    ),
  );
}

final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late io.Socket socket;
  late ConnectivityProvider connectivityProvider;
  AppLinks? _appLinks;

  @override
  void initState() {
    super.initState();
    connectivityProvider = Provider.of<ConnectivityProvider>(
      context,
      listen: false,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await connectivityProvider.initConnectivity(context);
    });
    socketIO();
    _initDeepLinks();
  }

  void socketIO() {
    SocketManager socketManager = SocketManager();
    io.Socket? socket = socketManager.socket;
    socket?.on('connect', (_) {
      debugPrint('connected to server');
    });
  }

  Future<void> _initDeepLinks() async {
    _appLinks = AppLinks();
    final initialLink = await _appLinks!.getInitialLink();
    if (initialLink != null) {
      await Future.delayed(const Duration(seconds: 4));
      _handleLink(initialLink);
    }
    _appLinks!.uriLinkStream.listen((Uri uri) {
      _handleLink(uri);
    });
  }

  void _handleLink(Uri uri) async {
    final ctx = navigatorKey.currentContext;
    if (ctx == null) return;

    final isHttpsLiveLink =
        uri.scheme == 'https' &&
        uri.host.toLowerCase() == 'sautiyafaraja.com' &&
        uri.pathSegments.isNotEmpty &&
        uri.pathSegments.first.toLowerCase() == 'live';
    final isCustomLiveLink = uri.scheme == 'syfplus' && uri.host == 'live';

    if (isHttpsLiveLink || isCustomLiveLink) {
      final roomId = isHttpsLiveLink && uri.pathSegments.length >= 2
          ? uri.pathSegments[1]
          : uri.queryParameters['roomId'];
      if (roomId != null && roomId.trim().isNotEmpty) {
        final isLoggedIn = Utils.checkLoginUser(context);
        if (isLoggedIn) {
          await _fetchRoomAndNavigate(roomId.trim());
        } else {
          Utils.navigatePage(ctx, const Login(), "2");
        }
      }
    } else if (uri.scheme == 'syfplus' && uri.host == 'story') {
      final userId = uri.queryParameters['userId'];
      final storyId = uri.queryParameters['storyId'];
      if (userId != null && storyId != null) {
        _openStoryFromLink(ctx, userId, storyId);
      }
    }
  }

  Future<void> _openStoryFromLink(
    BuildContext context,
    String userId,
    String storyId,
  ) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final feedProvider = Provider.of<FeedProvider>(context, listen: false);
      final userData = await feedProvider.fetchSingleStory(storyId);

      Navigator.of(context).pop();

      if (userData != null) {
        final singleUserList = [userData];
        final storyIndexInUser =
            userData.story?.indexWhere((s) => s.id.toString() == storyId) ?? -1;
        if (storyIndexInUser != -1) {
          Utils.navigatePage(
            context,
            StoryViewPage(
              typeStory: "feed",
              storyIndex: 0,
              storyList: singleUserList,
            ),
            "2",
          );
          return;
        }
      }
      showShortToast('Story not found', bgColor: Colors.red);
    } catch (e) {
      if (context.mounted) Navigator.of(context).pop();
      showShortToast('Failed to open story: $e', bgColor: Colors.red);
    }
  }

  /// Fetch room from Firestore, show loading dialog, then navigate or show error
  Future<void> _fetchRoomAndNavigate(String roomId) async {
    final BuildContext? context = navigatorKey.currentContext;
    if (context == null) return;

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final LiveUserListProvider liveUserListProvider =
          Provider.of<LiveUserListProvider>(context, listen: false);

      await liveUserListProvider.getprofile(Constant.userID);

      final docSnapshot = await firestore.FirebaseFirestore.instance
          .collection('live_rooms')
          .doc(roomId)
          .get();

      if (context.mounted) {
        Navigator.of(context).pop();
      }

      if (!docSnapshot.exists) {
        showShortToast('Live stream not found', bgColor: Colors.red);
        return;
      }

      final data = docSnapshot.data();
      final status = data?['status'];
      if (status != 'live') {
        showShortToast('Live stream has ended', bgColor: Colors.red);
        return;
      }

      if ((liveUserListProvider.profileModel.result?.length ?? 0) > 0) {
        if (context.mounted) {
          Utils.jumpToMultiLive(
            context: context,
            isHost: false,
            userId: Constant.userID ?? "",
            videoUrl: Constant.fakeVideoUrl,
            isFake: "0",
            roomId: roomId,
            userImage:
                liveUserListProvider.profileModel.result?[0].image.toString() ??
                "",
            name:
                liveUserListProvider.profileModel.result?[0].fullName
                    .toString() ??
                "",
            userName:
                liveUserListProvider.profileModel.result?[0].userName
                    .toString() ??
                "",
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();
      }
      showShortToast('Failed to join live stream', bgColor: Colors.red);
      debugPrint('Error fetching room: $e');
    }
  }

  void showShortToast(
    String message, {
    Color bgColor = Colors.black,
    Color textColor = Colors.white,
  }) {
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: bgColor,
      textColor: textColor,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 2,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LocaleBuilder(
      builder: (locale) {
        return MaterialApp(
          // getPages: AppRoutes.routes,
          navigatorKey: navigatorKey,
          navigatorObservers: [routeObserver],
          localizationsDelegates: Locales.delegates,
          supportedLocales: Locales.supportedLocales,
          locale: locale,
          themeMode: ThemeMode.system,
          debugShowCheckedModeBanner: false,
          builder: (context, child) {
            final performance = AdaptivePerformance.instance;
            final media = MediaQuery.of(context);
            final optimizedChild = MediaQuery(
              data: media.copyWith(
                disableAnimations: performance.reduceAnimations,
                accessibleNavigation:
                    media.accessibleNavigation || performance.reduceAnimations,
              ),
              child: child!,
            );
            return ResponsiveBreakpoints.builder(
              child: optimizedChild,
              breakpoints: [
                const Breakpoint(start: 0, end: 450, name: MOBILE),
                const Breakpoint(start: 451, end: 800, name: TABLET),
                const Breakpoint(start: 801, end: 1920, name: DESKTOP),
                const Breakpoint(start: 1921, end: double.infinity, name: '4K'),
              ],
            );
          },
          home: Splash(),
          scrollBehavior: const MaterialScrollBehavior().copyWith(
            dragDevices: {
              PointerDeviceKind.mouse,
              PointerDeviceKind.touch,
              PointerDeviceKind.stylus,
              PointerDeviceKind.unknown,
              PointerDeviceKind.trackpad,
            },
          ),
        );
      },
    );
  }
}

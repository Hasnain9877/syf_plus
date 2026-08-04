import '/utils/sharedpre.dart';
import '/utils/utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:url_launcher/url_launcher.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';
import '/widget/mytext.dart';

// Hosts that have native apps and support deep linking
const _appLinkHosts = {
  'youtube.com',
  'www.youtube.com',
  'youtu.be',
  'm.youtube.com',
  'instagram.com',
  'www.instagram.com',
  'facebook.com',
  'www.facebook.com',
  'm.facebook.com',
  'twitter.com',
  'www.twitter.com',
  'x.com',
  'www.x.com',
  'linkedin.com',
  'www.linkedin.com',
  'in.linkedin.com',
  'snapchat.com',
  'www.snapchat.com',
};

class Commonpage extends StatefulWidget {
  final String? url, title;
  final bool? multilanguage;
  const Commonpage({
    super.key,
    required this.url,
    this.title,
    this.multilanguage,
  });

  @override
  State<Commonpage> createState() => CommonpageState();
}

class CommonpageState extends State<Commonpage> {
  var loadingPercentage = 0;
  InAppWebViewController? webViewController;
  PullToRefreshController? pullToRefreshController;
  SharedPre sharedPref = SharedPre();
  Uri? fixedUri;
  String? fixedUrl;

  // true when the initial URL itself is a known app-link host
  bool _initialIsAppLink = false;

  @override
  void initState() {
    super.initState();
    debugPrint("url ========> ${widget.url}");
    fixedUri = Uri.parse(
      widget.url ?? "",
    ).replace(path: Uri.parse(widget.url ?? "").path.replaceAll("//", "/"));
    fixedUrl = fixedUri.toString();
    printLog("FIX tHos url $fixedUrl");

    // Check BEFORE the WebView loads so we can intercept the initial URL too
    final initialUri = Uri.tryParse(fixedUrl ?? "");
    if (initialUri != null) {
      final scheme = initialUri.scheme.toLowerCase();
      final host = initialUri.host.toLowerCase();
      if (scheme != 'http' && scheme != 'https') {
        // Non-http scheme as initial URL — launch externally after build
        _initialIsAppLink = true;
      } else if (_appLinkHosts.contains(host)) {
        _initialIsAppLink = true;
      }
    }

    if (_initialIsAppLink) {
      // Ask the user after the widget is built (can't show dialog in initState)
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _handleInitialAppLink(),
      );
    }

    pullToRefreshController =
        (kIsWeb) ||
            ![
              TargetPlatform.iOS,
              TargetPlatform.android,
            ].contains(defaultTargetPlatform)
        ? null
        : PullToRefreshController(
            onRefresh: () async {
              if (defaultTargetPlatform == TargetPlatform.android) {
                webViewController?.reload();
              } else if (defaultTargetPlatform == TargetPlatform.iOS ||
                  defaultTargetPlatform == TargetPlatform.macOS) {
                webViewController?.loadUrl(
                  urlRequest: URLRequest(
                    url: await webViewController?.getUrl(),
                  ),
                );
              }
            },
          );
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: colorPrimaryDark,
        body: setWebView(),
      );
    } else {
      return Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: white,
        appBar: Utils.myAppBarWithBack(
          context,
          widget.title ?? "",
          widget.multilanguage ?? false,
        ),
        body: Column(
          children: [
            Expanded(child: setWebView()),
            Utils.showBannerAd(context),
          ],
        ),
      );
    }
  }

  Future<void> _launchExternal(Uri uri) async {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Called once after build for URLs that are app-link hosts or non-http schemes.
  /// The WebView loaded about:blank so no GPU crash happens.
  /// User chooses: open in external app (pop page) OR load in webview.
  Future<void> _handleInitialAppLink() async {
    if (!mounted) return;
    final uri = Uri.tryParse(fixedUrl ?? "");
    if (uri == null) return;

    final scheme = uri.scheme.toLowerCase();
    final isNonWeb = scheme != 'http' && scheme != 'https';

    if (isNonWeb) {
      // Non-http schemes can't be rendered — launch directly, no dialog needed
      await _launchExternal(uri);
      if (mounted) Navigator.pop(context);
      return;
    }

    final openInApp = await _askOpenInApp(uri);
    if (!mounted) return;
    if (openInApp) {
      await _launchExternal(uri);
      if (mounted) Navigator.pop(context);
    } else {
      // Load actual URL now that user chose to stay in webview
      webViewController?.loadUrl(
        urlRequest: URLRequest(url: WebUri(fixedUrl ?? "")),
      );
    }
  }

  Future<bool> _askOpenInApp(Uri uri) async {
    if (!mounted) return false;
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: appbgcolor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: MyText(
          text: "open_link",
          multilanguage: true,
          color: white,
          fontsizeNormal: Dimens.textTitle,
          fontwaight: FontWeight.w600,
          fontstyle: FontStyle.normal,
        ),
        content: MyText(
          text: uri.host,
          multilanguage: false,
          color: gray,
          fontsizeNormal: Dimens.textSmall,
          fontwaight: FontWeight.w400,
          fontstyle: FontStyle.normal,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: MyText(
              text: "stay_in_browser",
              multilanguage: true,
              color: gray,
              fontsizeNormal: Dimens.textMedium,
              fontwaight: FontWeight.w500,
              fontstyle: FontStyle.normal,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              backgroundColor: colorPrimary.withAlpha(30),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: MyText(
              text: "open_app",
              multilanguage: true,
              color: colorPrimary,
              fontsizeNormal: Dimens.textMedium,
              fontwaight: FontWeight.w600,
              fontstyle: FontStyle.normal,
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Widget setWebView() {
    return Stack(
      children: [
        InAppWebView(
          initialSettings: InAppWebViewSettings(
            useHybridComposition: true,
            javaScriptEnabled: true,
            mediaPlaybackRequiresUserGesture: false,
            hardwareAcceleration: true,
          ),

          initialUrlRequest: URLRequest(
            url: WebUri(_initialIsAppLink ? 'about:blank' : (fixedUrl ?? "")),
          ),
          pullToRefreshController: pullToRefreshController,
          onWebViewCreated: (controller) async {
            webViewController = controller;
          },
          onLoadStart: (controller, url) async {
            setState(() {
              loadingPercentage = 0;
            });
          },
          shouldOverrideUrlLoading: (controller, navigationAction) async {
            final uri = navigationAction.request.url;
            if (uri == null) return NavigationActionPolicy.CANCEL;

            final scheme = uri.scheme.toLowerCase();
            final host = uri.host.toLowerCase();

            // Non-http/https schemes (intent://, youtube://, fb://, etc.)
            // can't be rendered in webview — launch externally right away
            if (scheme != 'http' && scheme != 'https') {
              await _launchExternal(uri);
              return NavigationActionPolicy.CANCEL;
            }

            // Known social / app-link hosts — ask user
            if (_appLinkHosts.contains(host)) {
              final openInApp = await _askOpenInApp(uri);
              if (openInApp) {
                await _launchExternal(uri);
                return NavigationActionPolicy.CANCEL;
              }
            }

            return NavigationActionPolicy.ALLOW;
          },
          onLoadStop: (controller, url) async {
            setState(() {
              loadingPercentage = 100;
            });
            pullToRefreshController?.endRefreshing();
          },
          onProgressChanged: (controller, progress) {
            setState(() {
              loadingPercentage = progress;
            });
          },
          onUpdateVisitedHistory: (controller, url, isReload) {
            debugPrint("onUpdateVisitedHistory url =========> $url");
          },
          onConsoleMessage: (controller, consoleMessage) {
            debugPrint("consoleMessage =========> $consoleMessage");
          },
        ),
        if (loadingPercentage < 100)
          LinearProgressIndicator(
            color: colorPrimary,
            backgroundColor: colorPrimaryDark,
            value: loadingPercentage / 100.0,
          ),
      ],
    );
  }
}

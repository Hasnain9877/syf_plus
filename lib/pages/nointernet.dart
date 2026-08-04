import 'dart:async';

import '/pages/mydownloads.dart';
import '/provider/connectivity_provider.dart';
import '/utils/color.dart';
import '/utils/utils.dart';
import '/widget/myimage.dart';
import '/widget/mytext.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NoInternet extends StatefulWidget {
  const NoInternet({super.key});

  @override
  State<NoInternet> createState() => NoInternetState();
}

class NoInternetState extends State<NoInternet> {
  Timer? _timer;
  late ConnectivityProvider connectivityProvider;

  @override
  void initState() {
    connectivityProvider = Provider.of<ConnectivityProvider>(
      context,
      listen: false,
    );
    _setTimer();
    super.initState();
  }

  Future<void> _setTimer() async {
    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) async {
      if (connectivityProvider.isOnline) {
        printLog("======== CANCELLED ========");
        timer.cancel();
        if (!mounted) return;
        Utils.redirectToMainPage(context: context);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: appbgcolor,
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Consumer<ConnectivityProvider>(
          builder: (context, connectivityProvider, child) {
            return _buildPage();
          },
        ),
      ),
    );
  }

  Widget _buildPage() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!connectivityProvider.isOnline)
              Container(
                alignment: Alignment.center,
                child: MyImage(
                  height: 150,
                  fit: BoxFit.contain,
                  imagePath: "ic_no_internet.png",
                  width: MediaQuery.sizeOf(context).width,
                ),
              ),
            const SizedBox(height: 25),
            MyText(
              color: Theme.of(context).colorScheme.surface,
              text: connectivityProvider.isOnline
                  ? "internet_gain_title"
                  : "no_internet",
              fontsizeNormal: 20,
              maxline: 5,
              multilanguage: true,
              overflow: TextOverflow.ellipsis,
              fontwaight: FontWeight.w600,
              textalign: TextAlign.center,
              fontstyle: FontStyle.normal,
            ),
            const SizedBox(height: 5),
            MyText(
              color: Theme.of(context).colorScheme.surface,
              text: connectivityProvider.isOnline
                  ? "internet_gain_desc"
                  : "no_internet_desc",
              fontsizeNormal: 13,
              maxline: 5,
              multilanguage: true,
              overflow: TextOverflow.ellipsis,
              fontwaight: FontWeight.w400,
              textalign: TextAlign.center,
              fontstyle: FontStyle.normal,
            ),
            /* Login Button */
            const SizedBox(height: 40),
            _buildRetryBtn(),
            const SizedBox(height: 20),
            _buildDownloadBtn(),
          ],
        ),
      ),
    );
  }

  Widget _buildRetryBtn() {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        if (connectivityProvider.isOnline) {
          if (!mounted) return;
          Utils.redirectToMainPage(context: context);
        }
      },
      child: Container(
        height: 45,
        constraints: BoxConstraints(
          minWidth: MediaQuery.of(context).size.width * 0.5,
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
        decoration: Utils.setGradientBGWithCenter(
          colorPrimary,
          colorPrimary.withValues(alpha: 0.6),
          colorPrimary.withValues(alpha: 0.4),
          8,
        ),
        child: MyText(
          color: white,
          text: connectivityProvider.isOnline ? "goto_home" : "retry",
          fontsizeNormal: 15,
          maxline: 5,
          multilanguage: true,
          overflow: TextOverflow.ellipsis,
          fontwaight: FontWeight.w600,
          textalign: TextAlign.center,
          fontstyle: FontStyle.normal,
        ),
      ),
    );
  }

  Widget _buildDownloadBtn() {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () {
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return const MyDownloads();
            },
          ),
        );
      },
      child: FittedBox(
        child: Container(
          height: 45,
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width * 0.5,
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: MyText(
            color: Theme.of(context).colorScheme.surface,
            text: "open_download",
            fontsizeNormal: 15,
            maxline: 5,
            multilanguage: true,
            overflow: TextOverflow.ellipsis,
            fontwaight: FontWeight.w600,
            textalign: TextAlign.center,
            fontstyle: FontStyle.normal,
          ),
        ),
      ),
    );
  }
}

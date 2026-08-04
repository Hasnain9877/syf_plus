import 'dart:io';
import '/utils/constant.dart';
import '/utils/utils.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '/pages/bottombar.dart';
import '/pages/intro.dart';
import '/provider/generalprovider.dart';
import '/utils/sharedpre.dart';
import '/widget/myimage.dart';
import 'package:provider/provider.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  final SharedPre sharedpre = SharedPre();
  late GeneralProvider splashdata;

  // Error-state tracking
  bool _hasError = false;
  bool _isRetrying = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    if (!mounted) return;
    setState(() {
      _hasError = false;
      _errorMessage = '';
      _isRetrying = false;
    });

    splashdata = Provider.of<GeneralProvider>(context, listen: false);

    try {
      final String seen = await sharedpre.read("seen") ?? "";
      if (!mounted) return;
      final generalFuture = splashdata.getGeneralsetting(context);

      Future<void>? introFuture;
      if (seen != "1") {
        introFuture = splashdata.getIntroPages();
      }
      await Future.wait([generalFuture, ?introFuture]);

      if (!mounted) return;

      if (seen == "1") {
        Utils.navigatePage(
          context,
          Bottombar(bottomIndex: 0, userId: Constant.userID, isAd: "0"),
          "1",
        );
      } else {
        final hasIntro =
            (splashdata.introScreenModel.status == 200 &&
            (splashdata.introScreenModel.result?.length ?? 0) > 0);
        if (hasIntro) {
          Utils.navigatePage(
            context,
            Intro(introList: splashdata.introScreenModel.result ?? []),
            "1",
          );
        } else {
          Utils.navigatePage(
            context,
            Bottombar(bottomIndex: 0, userId: Constant.userID, isAd: "0"),
            "1",
          );
        }
      }
    } on DioException catch (e) {
      debugPrint("Splash DioException: $e");
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isRetrying = false;
        if (e.type == DioExceptionType.connectionError ||
            e.error is SocketException) {
          _errorMessage =
              'Could not reach the server.\nPlease check your internet connection and try again.';
        } else if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout) {
          _errorMessage =
              'The request timed out.\nPlease check your connection and try again.';
        } else {
          _errorMessage =
              'A network error occurred (${e.type.name}).\nPlease try again.';
        }
      });
    } on SocketException catch (e) {
      debugPrint("Splash SocketException: $e");
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isRetrying = false;
        _errorMessage =
            'DNS resolution failed for "${Uri.parse(Constant.baseurl).host}".\n'
            'Please check your internet connection and try again.';
      });
    } catch (e) {
      debugPrint("Splash unknown error: $e");
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isRetrying = false;
        _errorMessage = 'An unexpected error occurred.\nPlease try again.';
      });
    }
  }

  Future<void> _retry() async {
    setState(() => _isRetrying = true);
    await _initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _hasError ? _buildErrorView() : _buildSplashView(),
    );
  }

  Widget _buildSplashView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MyImage(
            width: 100,
            height: 100,
            fit: BoxFit.fill,
            imagePath: "splash.png",
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            MyImage(
              width: 80,
              height: 80,
              fit: BoxFit.fill,
              imagePath: "splash.png",
            ),
            const SizedBox(height: 32),
            const Icon(
              Icons.wifi_off_rounded,
              size: 56,
              color: Color(0xFFE53935),
            ),
            const SizedBox(height: 16),
            const Text(
              'Connection Failed',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF212121),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF757575),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isRetrying ? null : _retry,
                icon: _isRetrying
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.refresh_rounded),
                label: Text(_isRetrying ? 'Retrying…' : 'Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1976D2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

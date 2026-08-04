import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../utils/color.dart';
import '../utils/dimens.dart';
import '../utils/utils.dart';
import '../widget/mytext.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String email;
  final String password;
  final bool isFromSignUp;

  const EmailVerificationScreen({
    super.key,
    required this.email,
    required this.password,
    required this.isFromSignUp,
  });

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  Timer? _timer;
  bool _isVerified = false;

  @override
  void initState() {
    super.initState();
    _sendVerificationEmail();
    _startPeriodicCheck();
  }

  Future<void> _sendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
      if (mounted) {
        Utils.displaySuccessMotionToast(
          context,
          "info",
          "Verification email sent to ${widget.email}",
          false,
        );
      }
    }
  }

  void _startPeriodicCheck() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      await _auth.currentUser?.reload();
      final user = _auth.currentUser;
      if (user != null && user.emailVerified) {
        _timer?.cancel();
        if (mounted) {
          setState(() => _isVerified = true);
          // Proceed to API login / register
          _proceedAfterVerification();
        }
      }
    });
  }

  Future<void> _proceedAfterVerification() async {
    if (widget.isFromSignUp) {
      // Navigate back to SignUP screen, which will call registerApi again
      if (mounted) {
        Navigator.of(context).pop(true); // signal verified
      }
    } else {
      // Login flow: go back to NormalLogin and let it call checkAndNavigate
      if (mounted) {
        Navigator.of(context).pop(true); // signal verified
      }
    }
  }

  Future<void> _logoutAndGoBack() async {
    _timer?.cancel();
    await _auth.signOut();
    if (mounted) {
      Navigator.of(context).pop(false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.email_outlined, size: 80, color: colorPrimary),
              const SizedBox(height: 20),
              MyText(
                color: white,
                text: "Email Verification Required",
                multilanguage: false,
                fontsizeNormal: Dimens.textTitle,
                fontwaight: FontWeight.bold,
                textalign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              MyText(
                color: white,
                text:
                    "We have sent a verification link to\n${widget.email}\nPlease verify your email before continuing.",
                multilanguage: false,
                fontsizeNormal: Dimens.textMedium,
                textalign: TextAlign.center,
                maxline: 4,
              ),
              const SizedBox(height: 12),
              MyText(
                color: Colors.white70,
                text:
                    "✉️ If you don't see the email, please check your spam folder.",
                multilanguage: false,
                fontsizeNormal: Dimens.textSmall,
                textalign: TextAlign.center,
                maxline: 2,
              ),
              const SizedBox(height: 30),
              if (!_isVerified) ...[
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 12,
                    ),
                  ),
                  onPressed: _sendVerificationEmail,
                  child: MyText(
                    color: white,
                    text: "Resend Email",
                    multilanguage: false,
                    fontsizeNormal: Dimens.textTitle,
                    fontwaight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: colorPrimary),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 12,
                  ),
                ),
                onPressed: _logoutAndGoBack,
                child: MyText(
                  color: colorPrimary,
                  text: "Logout",
                  multilanguage: false,
                  fontsizeNormal: Dimens.textTitle,
                  fontwaight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

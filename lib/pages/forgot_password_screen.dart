import 'package:email_validator/email_validator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '/utils/color.dart';
import '/utils/dimens.dart';
import '/utils/utils.dart';
import '/widget/mytext.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final TextEditingController emailController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> sendResetEmail() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      Utils.displaySuccessMotionToast(context, "info", "email_required", true);
      return;
    }
    if (!EmailValidator.validate(email)) {
      Utils.displaySuccessMotionToast(context, "info", "email_valid", true);
      return;
    }

    setState(() => isLoading = true);

    try {
      await _auth.sendPasswordResetEmail(email: email);
      if (!mounted) return;

      // Show success dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1C1C1E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: MyText(
            text: "Email Sent",
            multilanguage: false,
            color: Colors.white,
            fontsizeNormal: Dimens.textTitle,
            fontwaight: FontWeight.w700,
          ),
          content: MyText(
            text:
                "A password reset link has been sent to $email.\nPlease check your inbox.",
            multilanguage: false,
            color: Colors.white70,
            fontsizeNormal: Dimens.textMedium,
            maxline: 3,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context); // back to login screen
              },
              child: MyText(
                text: "OK",
                multilanguage: false,
                color: colorPrimary,
                fontwaight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    } on FirebaseAuthException catch (e) {
      String message = "Something went wrong";
      if (e.code == 'user-not-found') {
        message = "No account found with this email address.";
      }
      Utils.displaySuccessMotionToast(context, "error", message, false);
    } catch (e) {
      Utils.displaySuccessMotionToast(context, "error", e.toString(), false);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Header
              MyText(
                text: "Forgot Password?",
                multilanguage: false,
                color: Colors.white,
                fontsizeNormal: Dimens.textExtraBig,
                fontwaight: FontWeight.w700,
                textalign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              MyText(
                text:
                    "Enter your email address and we'll send you a link to reset your password.",
                multilanguage: false,
                color: Colors.white70,
                fontsizeNormal: Dimens.textMedium,
                textalign: TextAlign.center,
                maxline: 2,
              ),
              const SizedBox(height: 40),

              // Email field
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                cursorColor: Colors.white,
                style: GoogleFonts.inter(
                  fontSize: Dimens.textMedium,
                  color: Colors.white,
                ),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email, color: Colors.white),
                  hintText: "Email Address",
                  hintStyle: GoogleFonts.inter(
                    fontSize: Dimens.textMedium,
                    color: Colors.white70,
                  ),
                  filled: true,
                  fillColor: black,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Send button
              InkWell(
                onTap: isLoading ? null : sendResetEmail,
                child: Container(
                  width: double.infinity,
                  height: 55,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colorPrimary,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : MyText(
                          text: "Send Reset Link",
                          multilanguage: false,
                          color: Colors.white,
                          fontsizeNormal: Dimens.textTitle,
                          fontwaight: FontWeight.w600,
                        ),
                ),
              ),
              const SizedBox(height: 20),

              // Back to login
              InkWell(
                onTap: () => Navigator.pop(context),
                child: MyText(
                  text: "Back to Login",
                  multilanguage: false,
                  color: colorPrimary,
                  fontsizeNormal: Dimens.textMedium,
                  fontwaight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:zcanopy/pages/resetPassword.dart';
import 'package:pinput/pinput.dart';
import 'package:zcanopy/pages/settings.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:zcanopy/pages/network.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zcanopy/widgets/themed_page_background.dart';
import 'package:zcanopy/utils/theme_extensions.dart';

class CheckMailPage extends StatefulWidget {
  @override
  State<CheckMailPage> createState() => _CheckMailPage();
}

class _CheckMailPage extends State<CheckMailPage> {
//  const CheckMailPage({super.key});
  final TextEditingController otpController = TextEditingController();
  final database = Hive.box('myStore');
  var userID;
  bool _hasInitiatedOTP = false;
  bool _isSendingOTP = false;

  @override
  void initState() {
    super.initState();
    _hasInitiatedOTP = database.get('hasInitiatedOTP', defaultValue: false);
  }

  void _safeSetState(VoidCallback fn) {
    if (mounted) {
      try {
        fn();
      } catch (e) {
        debugPrint('Safe setState error: $e');
      }
    }
  }

  void initOneTimeCode() async {
    if (_isSendingOTP) return;
    _isSendingOTP = true;

    try {
      final payload = {
        "userID": database.get('userID'),
      };

      await postData1(payload);

      if (!mounted) return;
      _safeSetState(() => _hasInitiatedOTP = true);
      database.put('hasInitiatedOTP', true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("One-time code sent! Enter it below."),
          backgroundColor: Color.fromARGB(255, 169, 97, 14),
        ),
      );
    } catch (e) {
      debugPrint('Send OTP error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to send OTP. Please try again."),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      _isSendingOTP = false;
    }
  }

  void _confirmAndInitOTP() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Send OTP'),
        content: Text(
          _hasInitiatedOTP
              ? 'Do you want to resend the one-time code to your email?'
              : 'A one-time code will be sent to your email address. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              initOneTimeCode();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 169, 97, 14),
            ),
            child: const Text('Send', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void verifyOTP() async {
    String enteredOTP = otpController.text.trim();

    if (enteredOTP.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter the 4-digit code")),
      );
      return;
    }

    try {
      final payload = {"userID": database.get('userID'), "code": enteredOTP};
      final result = await postData(payload);

      if (result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("OTP verified successfully")),
        );
        Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => ResetPasswordPage()));
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Verification failed: ${e.message}")),
      );
    }
  }

  postData1(payload) async {
    try {
      final data = await NetworkService.post(
          'http://127.0.0.1:4000/users/get-reset-password-otp', payload);
      return data;
    } catch (e) {
      print(e);
      return {'success': false};
    }
  }

  postData(payload) async {
    try {
      final data = await NetworkService.post(
          'http://127.0.0.1:4000/gate-way/get-change-passsword-otp', payload);
      return data;
    } catch (e) {
      print(e);
      return {'success': false};
    }
  }

  @override
  Widget build(BuildContext context) {
    final brownColor = Color.fromARGB(255, 169, 97, 14);

    return Scaffold(
      body: ThemedPageBackground(
        lightOverlay: true,
        child: SafeArea(
          child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Positioned(
                top: 40,
                left: 16,
                child: _circleIcon(Icons.arrow_back, () {
                  Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => SettingsPage()));
                }, iconColor: context.appOnSurface),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: brownColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.email_outlined,
                    size: 80, color: brownColor.withOpacity(0.8)),
              ),
              const SizedBox(height: 40),
              Text(
                "Check your mail",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: context.appOnSurface),
              ),
              const SizedBox(height: 10),
              Text(
                _hasInitiatedOTP
                    ? "We have sent a one-time code to your email address.\nEnter it below to continue."
                    : "We will send a one-time code to your email address.\nTap the button below to get started.",
                textAlign: TextAlign.center,
                style: TextStyle(color: context.appMutedTextColor),
              ),
              const SizedBox(height: 40),
              if (!_hasInitiatedOTP)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brownColor,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _confirmAndInitOTP,
                  child: Text(
                    _isSendingOTP ? 'Sending...' : 'Send One-Time Code',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w500),
                  ),
                ),
              if (_hasInitiatedOTP) ...[
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Pinput(
                      length: 4, // number of digits
                      controller: otpController,
                      showCursor: true,
                      onCompleted: (value) {
                        print("Entered OTP: $value");
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brownColor,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    verifyOTP();
                  },
                  child: const Text("Verify",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w500)),
                ),
                const SizedBox(height: 15),
                GestureDetector(
                  onTap: _confirmAndInitOTP,
                  child: Text.rich(
                    TextSpan(
                      text: "Didn’t receive the email? ",
                      style: TextStyle(color: context.appMutedTextColor),
                      children: [
                        TextSpan(
                            text: "resend code",
                            style: TextStyle(
                                color: brownColor, fontWeight: FontWeight.w500)),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ))
    )
  );
  }

  static Widget _circleIcon(IconData icon, VoidCallback onTap,
      {Color? iconColor}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon,
            size: 20, color: iconColor ?? Color.fromARGB(255, 169, 97, 14)),
      ),
    );
  }
}

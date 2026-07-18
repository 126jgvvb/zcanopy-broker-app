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
  List<String> otp = ["", "", "", "", "", ""]; // 6-digit OTP
  var userID;

  @override
  void initState() {
    super.initState();
    initOneTimeCode();
  }

  void initOneTimeCode() async {

    
      ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("one time otp sent!"),
        backgroundColor: Color.fromARGB(255, 169, 97, 14)
      ),
    );

    //-----------stoppong here first-----------
    
    final payload = {
      "userID": database.get('userID'),
    };

    final response = await postData1(payload);
    if (response.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("one time otp sent!"),
          backgroundColor: Color.fromARGB(255, 169, 97, 14),
        ),
      );
    }
  }

  void verifyOTP() async {
    String onetTimeOTP = otp.join();

    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => ResetPasswordPage()));

//---------------stoppping here for now---------------

    try {
      // Sign in the user
      //  await FirebaseAuth.instance.signInWithCredential(credential);

//or
      final payload = {"userID": database.get('userID'), "code": onetTimeOTP};

      final result = await postData(payload);

      if (result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("otp successfully sent")),
        );
      }


      // TODO: Navigate to home page
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => ResetPasswordPage()));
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
    }
  }

  postData(payload) async {
    try {
      final data = await NetworkService.post(
          'http://127.0.0.1:4000/gate-way/get-change-passsword-otp', payload);
      return data;
    } catch (e) {
      print(e);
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
                "We have sent a one time otp to your email address.\n Enter otp to continue",
                textAlign: TextAlign.center,
                style: TextStyle(color: context.appMutedTextColor),
              ),
              const SizedBox(height: 40),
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
                      // TODO: verify with Firebase or your backend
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
                  onTap: initOneTimeCode,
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

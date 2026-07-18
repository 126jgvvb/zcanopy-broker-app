import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:zcanopy/pages/profile.dart';
import 'package:zcanopy/pages/network.dart';
import 'package:zcanopy/pages/signup.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zcanopy/pages/session.dart';
import 'package:zcanopy/pages/login.dart';
import 'package:zcanopy/widgets/themed_page_background.dart';
import 'package:zcanopy/utils/theme_extensions.dart';


class AccountDeletionPage extends StatefulWidget {
  final String email;
  const AccountDeletionPage({super.key, required this.email});

  @override
  State<AccountDeletionPage> createState() =>
      _AccountDeletionPageState();
}

class _AccountDeletionPageState extends State<AccountDeletionPage> {
  List<String> otp = ["", "", "", ""]; // store OTP digits
  final TextEditingController otpController = TextEditingController();
  final database = Hive.box('myStore');
  bool isDeleting = false;
  int _secondsRemaining = 60;
  Timer? _timer;
  bool isVerifying = false;

  @override
  void initState() {
    super.initState();
    startTimer();
    initOneTimeCode();
  }

  void startTimer() {
    _secondsRemaining = 60;
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        timer.cancel();
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  void _onNumberTap(String number) {
    for (int i = 0; i < otp.length; i++) {
      if (otp[i].isEmpty) {
        setState(() {
          otp[i] = number;
        });
        break;
      }
    }
  }

  void _onBackspace() {
    for (int i = otp.length - 1; i >= 0; i--) {
      if (otp[i].isNotEmpty) {
        setState(() {
          otp[i] = "";
        });
        break;
      }
    }
  }

  Future<void> forceLogout(BuildContext context) async {
    await database.clear();
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  Future<void> _initOTPVerification(context) async {
     final isSessionValid = await SessionService.validateSession();
    if (!isSessionValid) {
      if (mounted) {
        await forceLogout(context);
      }
    }
   
    if (isVerifying) return;
    setState(() => isVerifying = true);

    try {
      var obj = {
        "email": database.get('email'),
        "code": otp,
        "userID": database.get('userID')
      };
      final response = await postData(obj);

      if (response.success) {
        deleteAccount();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Email verification failed!")),
        );

        debugPrint("Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Network error: $e");
    } finally {}
  }

  Future<void> deleteAccount() async {
    database.delete('userID');
    setState(() => isDeleting = false);

            Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const SignUpPage()));
  }

  void _verifyOtp(context) {
    String code = otp.join();
    if (code.length == 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Verifying code: $code")),
      );
      // API to verify OTP with email
      _initOTPVerification(context);

      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const ProfileFormPage()));
    }
  }

  void initOneTimeCode() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text("one time otp sent!"),
          backgroundColor: Color.fromARGB(255, 169, 97, 14)),
    );

    //-----------stopping here first-----------

    final payload = {
      "userID": database.get('userID'),
    };

    final response = await postData1(payload);
    if (response.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("account deletion code sent!"),
          backgroundColor: Color.fromARGB(255, 169, 97, 14),
        ),
      );
    }
  }

  postData1(payload) async {
    try {
      final data = await NetworkService.post(
          'http://127.0.0.1:4000/users/get-account-deletion-code', payload);
      return data;
    } catch (e) {
      print(e);
    }
  }

  postData(payload) async {
    try {
      final data = await NetworkService.post(
          'http://127.0.0.1:4000/gate-way/verify-email-otp', payload);
      return data;
    } catch (e) {
      print(e);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _buildOtpBox(String digit, bool isActive) {
    return Container(
      width: 60,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? Colors.blue : Color.fromARGB(255, 169, 97, 14),
          width: 2,
        ),
      ),
      child: Text(
        digit,
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildNumberButton(String number) {
    return GestureDetector(
      onTap: () => _onNumberTap(number),
      child: Container(
        alignment: Alignment.center,
        child: Text(
          number,
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: context.appSurface,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: context.appOnSurface),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text("Account Deletion code",
              style: TextStyle(color: context.appOnSurface)),
          centerTitle: true,
        ),
        body: ThemedPageBackground(
          lightOverlay: true,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
                  SizedBox(height: 40),
                  Text(
                    "Code has been sent to ${widget.email}",
                    style: TextStyle(fontSize: 16, color: context.appOnSurface),
                  ),
                  SizedBox(height: 30),

                  /// OTP Boxes
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // OTP input
                        Pinput(
                          length: 4, // number of digits
                          controller: otpController,
                          showCursor: true,
                          onCompleted: (value) {
                            print("Entered code: $value");
                            // TODO: verify with Firebase or your backend
                          },
                        ),
                      ]),
                  SizedBox(height: 20),

                  /// Resend
                  _secondsRemaining > 0
                      ? Text(
                          "Resend code in $_secondsRemaining s",
                          style: TextStyle(
                            color: Color.fromARGB(255, 169, 97, 14),
                          ),
                        )
                      : TextButton(
                          onPressed: () async {
                            // Call resend email API
                            initOneTimeCode();
                            startTimer();
                          },
                          child: Text("Resend Code",
                              style: TextStyle(
                                color: Color.fromARGB(255, 169, 97, 14),
                              )),
                        ),

                  SizedBox(height: 30),

                  /// Verify Button
                  ElevatedButton(
                    onPressed: () {
                      //  _initOTPVerification(context);
                      //   _verifyOtp(context);

                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ProfileFormPage()));
                    }, //  _verifyOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 169, 97, 14),
                      padding:
                          EdgeInsets.symmetric(horizontal: 100, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text("Verify",
                        style: TextStyle(fontSize: 18, color: Colors.white)),
                  ),

                  Spacer(),
                ],
              ),
            ));
          }
  }


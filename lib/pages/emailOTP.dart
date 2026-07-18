import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:zcanopy/pages/profile.dart';
import 'package:zcanopy/pages/network.dart';
import 'package:zcanopy/services/api_service.dart';
import 'package:zcanopy/widgets/themed_page_background.dart';
import 'package:zcanopy/utils/theme_extensions.dart';

class EmailOtpVerificationPage extends StatefulWidget {
  final String email;
  const EmailOtpVerificationPage({super.key, required this.email});

  @override
  State<EmailOtpVerificationPage> createState() =>_EmailOtpVerificationPageState();
}

class _EmailOtpVerificationPageState extends State<EmailOtpVerificationPage> {
  List<String> otp = ["", "", "", ""]; // store OTP digits
  final TextEditingController otpController = TextEditingController();
  final database = Hive.box('myStore');
  final _apiService = ApiService();
  int _secondsRemaining = 60;
  Timer? _timer;
  bool isVerifying = false;

  @override
  void initState() {
    super.initState();
    initOneTimeCode();
    startTimer();
  }

  void initOneTimeCode() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text("one time otp sent!"),
          backgroundColor: Color.fromARGB(255, 169, 97, 14)),
    );

    try {
      final response = await _apiService.requestEmailOTP(
        userId: database.get('userID'),
      );
      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("email verification code sent!"),
            backgroundColor: Color.fromARGB(255, 169, 97, 14),
              ),
            );
          }
  }
     catch (e) {
      print('Error requesting email OTP: $e');
    }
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

  Future<void> _initOTPVerification(context) async {
    if (isVerifying) return;
    setState(() => isVerifying = true);

    try {
      final response = await _apiService.verifyEmailOTP(
        email: database.get('email'),
        code: otpController.text,
        userId: database.get('userID'),
      );

      if (response['success'] == true) {
        setState(() {
          if (response['verified'] == true) {
            database.put('userID', response['userID']);
            database.put('emailVerified', true);

            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const ProfileFormPage()));
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Email verification failed!")),
        );

        debugPrint("Error: ${response['message']}");
      }
    } catch (e) {
      debugPrint("Network error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Network error. Please try again.")),
      );
    } finally {
      setState(() => isVerifying = false);
    }
  }

  void _verifyOtp(context) {
    String code = otpController.text;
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

  void _resendCode() async {
    try {
      final response = await _apiService.requestEmailOTP(
        userId: database.get('userID'),
      );
      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Verification code resent!"),
            backgroundColor: Color.fromARGB(255, 169, 97, 14),
          ),
        );
        startTimer();
      }
    } catch (e) {
      print('Error resending OTP: $e');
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
          title: Text("Email Code Verification",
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
                            print("Entered OTP: $value");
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
                          onPressed: () {
                            // Call resend email API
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
            )
          );
        }
  }


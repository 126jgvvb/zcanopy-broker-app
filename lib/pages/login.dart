import 'package:flutter/material.dart';
import 'package:zcanopy/pages/signup.dart';
import 'package:zcanopy/pages/homeScreen.dart';
import 'package:zcanopy/pages/checkEmail.dart';
import 'package:zcanopy/pages/firebaseLogin.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:zcanopy/widgets/themed_page_background.dart';
import 'package:zcanopy/utils/theme_extensions.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:zcanopy/services/api_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final database = Hive.box('myStore');

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool isLogging = false;

  @override
  void initState() {
    super.initState();
    _ensureDeviceId();
  }

  Future<void> _ensureDeviceId() async {
    if (database.get('deviceId') != null) return;

    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;

    database.put('deviceId', androidInfo.id);
  }

  final _apiService = ApiService();

  Future<bool> _logIntoAccount() async {
    if (!_formKey.currentState!.validate()) return false;

    setState(() => isLogging = true);

    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();

      final response = await _apiService.login(
        email: emailController.text.trim(),
        password: passwordController.text,
        deviceId: database.get('deviceId'),
        fcmToken: fcmToken,
      );

      if (response['success'] == true) {
        database.put('userID', response['user']['id']);
        database.put('sessionID', response['sessionID']);

        final brokerCode = response['brokerCode'] ?? database.get('brokerCode');
        if (brokerCode != null && fcmToken != null) {
          await _apiService.updateBrokerFCMToken(
            brokerCode: brokerCode.toString(),
            fcmToken: fcmToken,
            deviceId: database.get('deviceId')?.toString(),
          );
        }

        print("UserID:$response['user']['id'] and sessionID:$response['sessionID']");

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Login successful"),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const BottomNavBar()),
        );

        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? "Login failed"),
            backgroundColor: Colors.red,
          ),
        );
        return false;
      }
    } catch (e) {
      debugPrint("Login error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Network error. Please try again."),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    } finally {
      setState(() => isLogging = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ThemedPageBackground(
        lightOverlay: true,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 50),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),

              // App Icon
              Center(child: Image.asset('assets/midLOGO.png', height: 120)),
              const SizedBox(height: 20),

              // Title
              Text(
                "Login to Your Account",
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: context.appOnSurface),
              ),
              const SizedBox(height: 30),

              // Form
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Email
                    SizedBox(
                      width: 300,
                      child:                       TextFormField(
                        controller: emailController,
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 4,
                            horizontal: 10,
                          ),
                          prefixIcon: Icon(
                            Icons.email_outlined,
                            color: Color.fromARGB(255, 169, 97, 14),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Color.fromARGB(255, 169, 97, 14),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Color.fromARGB(255, 169, 97, 14),
                              width: 2,
                            ),
                          ),
                          floatingLabelStyle: TextStyle(
                            color: Color.fromARGB(255, 169, 97, 14),
                          ),
                          labelText: "Email",
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: context.appInputFillColor,
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? "Enter email"
                            : null,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Password
                    SizedBox(
                      width: 300,
                      child: TextFormField(
                        controller: passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          contentPadding: EdgeInsets.symmetric(horizontal: 10),
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: Color.fromARGB(255, 169, 97, 14),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Color.fromARGB(255, 169, 97, 14),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Color.fromARGB(255, 169, 97, 14),
                              width: 2,
                            ),
                          ),
                          floatingLabelStyle: TextStyle(
                            color: Color.fromARGB(255, 169, 97, 14),
                          ),
                          labelText: "Password",
                          border: const OutlineInputBorder(),
                          filled: true,
                          fillColor: context.appInputFillColor,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) => value == null || value.isEmpty
                            ? "Enter password"
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),

              // Remember me + Forgot password
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: _rememberMe,
                        onChanged: (val) {
                          setState(() => _rememberMe = val ?? false);
                        },
                      ),
                      const Text("Remember me"),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => CheckMailPage()),
                      );
                    },
                    child: const Text(
                      "Forgot the password?",
                      style: TextStyle(color: Color.fromARGB(255, 169, 97, 14)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Sign in button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      // TODO: handle login
                      _logIntoAccount();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromARGB(255, 169, 97, 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: isLogging
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : const Text(
                          "Sign in",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),

              // Divider with text
              Row(
                children: const [
                  Expanded(child: Divider(thickness: 1)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text("or continue with"),
                  ),
                  Expanded(child: Divider(thickness: 1)),
                ],
              ),
              const SizedBox(height: 20),

              // Social buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [_socialIcon("assets/zgoogle.png")],
              ),
              const SizedBox(height: 30),

              // Sign up link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? "),
                  GestureDetector(
                    onTap: () {
                      print('check...');
                      // Navigate to Sign up
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const SignUpPage()),
                      );
                    },
                    child: const Text(
                      "Sign up",
                      style: TextStyle(
                        color: Color.fromARGB(255, 169, 97, 14),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _socialIcon(String path) {
    return GestureDetector(
      onTap: () {
        // handle social login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => GoogleLoginPage2()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Image.asset(path, height: 28),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:zcanopy/pages/login.dart';
import 'package:zcanopy/pages/homeScreen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:zcanopy/services/api_service.dart';
import 'package:zcanopy/widgets/themed_page_background.dart';
import 'package:zcanopy/utils/theme_extensions.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({Key? key}) : super(key: key);

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final database = Hive.box('myStore');
  final _apiService = ApiService();

  bool agreeToTerms = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;

  final brokerCodeController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final brokerBrandNameController = TextEditingController();

  bool isSigningUp = false;

  Future<String?> _getDeviceId() async {
    var deviceId = database.get('deviceId');
    if (deviceId != null && deviceId.toString().isNotEmpty) {
      return deviceId.toString();
    }

    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    deviceId = androidInfo.id;

    await database.put('deviceId', deviceId);
    return deviceId.toString();
  }

  Future<void> _setupAccount(BuildContext context) async {
    setState(() => isSigningUp = true);

    try {
      final deviceId = await _getDeviceId();
      final fcmToken = await FirebaseMessaging.instance.getToken();

      final response = await _apiService.setupBrokerAccount(
        brokerCode: brokerCodeController.text.trim(),
        password: passwordController.text,
        deviceId: deviceId ?? '',
        brokerBrandName: brokerBrandNameController.text.trim().isEmpty ? null : brokerBrandNameController.text.trim(),
      );

      if (response['success'] == true) {
        print("setup results: ${response}");

        final broker = response['broker'] ?? {};

        database.put('userID', response['id'] ?? broker['id']);
        database.put('brokerCode', response['brokerCode'] ?? broker['brokerCode']);
        database.put('email', response['email'] ?? broker['email']);
        database.put('username', response['username'] ?? broker['username']);
        database.put('deviceId', response['deviceId'] ?? deviceId);
        database.put('sessionID', response['sessionId']);
        database.put('sessionToken', response['sessionToken']);
        if (response['brokerBrandName'] != null) {
          database.put('brokerBrandName', response['brokerBrandName']);
        }

        final savedBrokerCode = response['brokerCode'] ?? broker['brokerCode'];
        if (savedBrokerCode != null && fcmToken != null) {
          await _apiService.updateBrokerFCMToken(
            brokerCode: savedBrokerCode.toString(),
            fcmToken: fcmToken,
            deviceId: deviceId,
          );
        }

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const BottomNavBar()),
        );
      } else {
        debugPrint("Error: ${response['message'] ?? 'Setup failed'}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response['message'] ?? "Setup failed"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      debugPrint("Network error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Network error. Please try again."),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => isSigningUp = false);
    }
  }

  @override
  void dispose() {
    brokerCodeController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: ThemedPageBackground(
      lightOverlay: true,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(Icons.arrow_back,
                      size: 28, color: context.appOnSurface),
                ),
                const SizedBox(height: 30),
                Image.asset(
                  'assets/midLOGO.png',
                  height: 120,
                ),
                const SizedBox(height: 20),
                Text(
                  "Activate Your Broker Account",
                  style: TextStyle(
                      fontSize: 22,
                      color: context.appPrimaryBrown,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    "Enter the broker code you were given, then set a password to finish setting up your account.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 20),

                // Broker code field
                _buildTextField(
                  context: context,
                  controller: brokerCodeController,
                  hint: "Broker Code",
                  icon: Icons.badge_outlined,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Enter your broker code";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                // Password field
                _buildTextField(
                  context: context,
                  controller: passwordController,
                  hint: "New Password",
                  icon: Icons.lock_outline,
                  obscure: obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return "Password must be at least 6 characters";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                // Confirm Password field
                _buildTextField(
                  context: context,
                  controller: confirmPasswordController,
                  hint: "Confirm Password",
                  icon: Icons.lock_outline,
                  obscure: obscureConfirmPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        obscureConfirmPassword = !obscureConfirmPassword;
                      });
                    },
                  ),
                  validator: (value) {
                    if (value != passwordController.text) {
                      return "Passwords do not match";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                // Broker Brand Name field
                _buildTextField(
                  context: context,
                  controller: brokerBrandNameController,
                  hint: "Broker Brand Name (optional)",
                  icon: Icons.business_outlined,
                  validator: (value) {
                    return null;
                  },
                ),

                const SizedBox(height: 10),

                // Agree to terms
                Row(
                  children: [
                    Checkbox(
                      activeColor: Color.fromARGB(255, 169, 97, 14),
                      value: agreeToTerms,
                      onChanged: (value) {
                        setState(() => agreeToTerms = value!);
                      },
                    ),
                    const Expanded(
                      child: Text(
                        "I agree to the Terms & Conditions",
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Sign up button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 169, 97, 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: isSigningUp
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              if (!agreeToTerms) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("You must agree to the terms."),
                                  ),
                                );
                                return;
                              }
                              _setupAccount(context);
                            }
                          },
                    child: isSigningUp
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white),
                          )
                        : const Text(
                            "Set up account",
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                  ),
                ),

                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Already have an account? "),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const LoginPage()));
                      },
                      child: const Text(
                        "Sign in",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 169, 97, 14)),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    ));
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    final primary = context.appPrimaryBrown;
    return SizedBox(
      width: 300,
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        validator: validator,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 4, horizontal: 12),
          hintText: hint,
          hintStyle: TextStyle(color: primary, fontSize: 13.0),
          prefixIcon: Icon(
            icon,
            color: primary,
          ),
          suffixIcon: suffixIcon,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: primary),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: primary, width: 2),
          ),
          filled: true,
          fillColor: context.appInputFillColor,
        ),
      ),
    );
  }
}

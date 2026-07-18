import 'package:flutter/material.dart';
import 'package:zcanopy/pages/network.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:zcanopy/pages/settings.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zcanopy/pages/session.dart';
import 'package:zcanopy/pages/login.dart';
import 'package:zcanopy/widgets/themed_page_background.dart';
import 'package:zcanopy/utils/theme_extensions.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  final database = Hive.box('myStore');
  var userID;
  final brownColor = Color.fromARGB(255, 169, 97, 14);

  String password = '';
  String confirmPassword = '';

  @override
  void initState() {
    super.initState();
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

  void resetPassword() async {
  final isSessionValid = await SessionService.validateSession();
    if (!isSessionValid) {
      if (mounted) {
        await forceLogout(context);
      }
    }

    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Your password was successfully reset!")),
      );

      final payload = {"userID": userID, "code": confirmPassword};

      final result = await postData(payload);

      if (result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Phone verification successful!")),
        );

        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => SettingsPage()));
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Phone verification successful!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Password reset failed")),
      );
    }
  }

  postData(payload) async {
    try {
      final data = await NetworkService.post(
          'http://127.0.0.1:4000/gate-way/verify-phone-otp', payload);
      return data;
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text("Create new password", style: TextStyle(color: context.appOnSurface)),
          centerTitle: true,
          backgroundColor: context.appSurface,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: context.appOnSurface),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: ThemedPageBackground(
          lightOverlay: true,
          child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 30),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Your new password must be different\nfrom previous used passwords.",
                      style: TextStyle(color: context.appMutedTextColor),
                    ),
                  ),
                  const SizedBox(height: 30),
                  TextFormField(
                    obscureText: _obscurePass,
                    decoration: InputDecoration(
                      labelText: "Password",
                      contentPadding: EdgeInsets.symmetric(horizontal: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                            _obscurePass
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey),
                        onPressed: () =>
                            setState(() => _obscurePass = !_obscurePass),
                      ),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30)),
                      focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: brownColor)),
                      floatingLabelStyle:
                          TextStyle(color: Color.fromARGB(255, 169, 97, 14)),
                    ),
                    onChanged: (value) => password = value,
                    validator: (val) => val != null && val.length >= 8
                        ? null
                        : 'At least 8 characters',
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    obscureText: _obscureConfirm,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 20),
                      labelText: "Confirm Password",
                      suffixIcon: IconButton(
                        icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey),
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30)),
                      focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: brownColor)),
                      floatingLabelStyle:
                          TextStyle(color: Color.fromARGB(255, 169, 97, 14)),
                    ),
                    onChanged: (value) => confirmPassword = value,
                    validator: (val) =>
                        val == password ? null : 'Passwords do not match',
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brownColor,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(
                          content: Text("Password reset successfully!"),
                          backgroundColor: Colors.green,
                        ));
                      }
                    },
                    child: const Text("Reset Password",
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            ),
          ),
        )));
  }
}

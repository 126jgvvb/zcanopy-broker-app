import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:zcanopy/pages/homeScreen.dart';
import 'package:hive_flutter/hive_flutter.dart';

class GoogleLoginPage2 extends StatefulWidget {
  const GoogleLoginPage2({super.key});

  @override
  State<GoogleLoginPage2> createState() => _GoogleLoginPageState();
}

class _GoogleLoginPageState extends State<GoogleLoginPage2> {
  bool isLoading = false;
  final database = Hive.box('myStore');

  Future<void> signInWithGoogle() async {
    try {
      setState(() => isLoading = true);

      // Step 1 – Use the singleton instance
      //final GoogleSignIn googleSignIn =
      GoogleSignIn.instance.initialize(
        serverClientId:
            "361663672020-hcne0osolr1iusi02sce2tkhocdar7hm.apps.googleusercontent.com",
      );
      // Optional: initialize the instance with scopes if needed, before calling sign-in methods
      // await googleSignIn.initialize(scopes: ['email', 'profile']);

      // Step 2 – Trigger Google Sign-In flow
      final GoogleSignInAccount? googleUser = await GoogleSignIn.instance
          .authenticate(); // Call signIn on the instance
      if (googleUser == null) {
        // setState(() => isLoading = false); // Assuming isLoading state variable
        return; // User cancelled
      }

      // Step 3 – Get auth details
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Step 4 – Create Firebase credential
      final credential = GoogleAuthProvider.credential(
        //  accessToken: googleAuth .accessToken, // Use the token from googleAuth
        idToken: googleAuth.idToken,
      );

      // Step 5 – Sign in to Firebase
      await FirebaseAuth.instance.signInWithCredential(credential);

      final user = FirebaseAuth.instance.currentUser;

      // Store user data in Hive
      database.put("username", user?.displayName);
      database.put("email", user?.email);
      database.put("photoURL", user?.photoURL);
      database.put("userID", user?.uid);
      database.put("loginType", "google");
      // Google/Firebase login has no backend broker session, so store a
      // stable local session marker so the splash router keeps the user in.
      database.put("sessionID", user?.uid);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Welcome, ${user?.displayName}!')));

      // Navigate to profile page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => BottomNavBar()),
      );
    } catch (e) {
      print('Error during Google sign-in: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Login failed: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.brown.shade100,
      body: Center(
        child: isLoading
            ? CircularProgressIndicator(color: Colors.brown)
            : ElevatedButton.icon(
                onPressed: signInWithGoogle,
                icon: Image.asset('assets/zgoogle.png', height: 24),
                label: const Text(
                  'Continue with Google',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
      ),
    );
  }
}

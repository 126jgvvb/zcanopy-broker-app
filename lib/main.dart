import 'package:flutter/material.dart';
import 'package:zcanopy/pages/login.dart';
import 'package:zcanopy/pages/network.dart';
import 'package:zcanopy/pages/signup.dart';
import 'package:zcanopy/pages/welcome.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:zcanopy/services/notification_service.dart';
import 'package:zcanopy/services/api_service.dart';
import 'package:zcanopy/services/cloudinary_service.dart';
import 'package:zcanopy/pages/homeScreen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:zcanopy/theme/app_theme.dart';
import 'package:zcanopy/theme/theme_controller.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  var box = await Hive.openBox('notifications');
  await box.add({
    "title": message.notification?.title ?? "ZCanopy Update",
    "body": message.notification?.body ?? "",
    "time": DateTime.now().toString(),
  });
  _showNotification(message);
}

void _showNotification(RemoteMessage message) async {
  const AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
    'zcanopy_channel',
    'ZCanopy Alerts',
    importance: Importance.max,
    priority: Priority.high,
  );
  const NotificationDetails platformChannelSpecifics =
      NotificationDetails(android: androidPlatformChannelSpecifics);

  await flutterLocalNotificationsPlugin.show(
    0,
    message.notification?.title ?? 'ZCanopy Update',
    message.notification?.body ?? 'You have a new update!',
    platformChannelSpecifics,
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('myStore');
  await Hive.openBox('notifications');

  await CloudinaryService.configure(
    cloudName: 'x318hfua',
    uploadPreset: 'myFirstPreset',
  );

  themeController.init();

  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  await MobileAds.instance.initialize();

  runApp(const ZCanopy());
}

class ZCanopy extends StatelessWidget {
  const ZCanopy({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeController.themeMode,
          home: const SplashWrapper(),
        );
      },
    );
  }
}

class SplashWrapper extends StatefulWidget {
  const SplashWrapper({super.key});

  @override
  State<SplashWrapper> createState() => _SplashWrapperState();
}

class _SplashWrapperState extends State<SplashWrapper> {
  final database = Hive.box('myStore');
  late Box notificationsBox;
  var userID;
  var sessionID;

  @override
  void initState() {
    super.initState();
    notificationsBox = Hive.box('notifications');
    userID = database.get('userID');
    sessionID = database.get('sessionID');
    _setupFcm();
    NotificationService().init();

    Future.delayed(const Duration(seconds: 3), () {
      _handleNavigation();
    });
  }

  void _setupFcm() async {
    FirebaseMessaging.instance.getToken().then((token) {
      debugPrint('FCM Token: $token');
      if (token != null && userID != null) {
        final box = Hive.box('myStore');
        final brokerCode = box.get('brokerCode');
        if (brokerCode != null && brokerCode.toString().isNotEmpty) {
          ApiService().updateBrokerFCMToken(
            brokerCode: brokerCode.toString(),
            fcmToken: token,
            deviceId: box.get('deviceId')?.toString(),
          );
        }
      }
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      await notificationsBox.add({
        "title": message.notification?.title ?? "ZCanopy Alert",
        "body": message.notification?.body ?? "",
        "time": DateTime.now().toString(),
      });

      if (message.data['action'] == 'LOGOUT') {
        Hive.box('myStore').clear();
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
          );
        }
      } else {
        _showNotification(message);
      }
      if (mounted) setState(() {});
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      await notificationsBox.add({
        "title": message.notification?.title ?? "ZCanopy Alert",
        "body": message.notification?.body ?? "",
        "time": DateTime.now().toString(),
      });
      debugPrint('Notification clicked!');
    });
  }

  void _handleNavigation() {
    if (userID == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SignUpPage()),
      );
    } else if (database.get('loginType') == 'google' && userID != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const BottomNavBar()),
      );
    } else if (sessionID == null && userID != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    } else if (sessionID != null && userID != null) {
      redirectToHomePage();
    }
  }

  void redirectToHomePage() async {
    final payload = {"userID": userID, "sessionID": sessionID};
    final response = await postData(payload);

    if (response.success) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const BottomNavBar()),
      );
    }
  }

  postData(payload) async {
    try {
      final data = await NetworkService.post(
        'http://127.0.0.1:4000/gate-way/check-session-id-validity',
        payload,
      );
      return data;
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Image.asset('assets/splashScreen.png', fit: BoxFit.cover),
      ),
    );
  }
}

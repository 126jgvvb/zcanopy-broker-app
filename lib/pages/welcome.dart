import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:zcanopy/pages/signup.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:zcanopy/widgets/themed_page_background.dart';
import 'package:zcanopy/utils/theme_extensions.dart';

class OnBoardingScreen extends StatefulWidget {
  const OnBoardingScreen({super.key});

  @override
  State<OnBoardingScreen> createState() => _OnBoardingScrren();
}

class _OnBoardingScrren extends State<OnBoardingScreen> {
  final PageController _ctrl = PageController();
  bool isLastPage = false;
  final database = Hive.box('myStore');
  var userID;

  @override
  void initState() {
    super.initState();

    userID = database.get('userID');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ThemedPageBackground(
        lightOverlay: true,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            PageView(
              controller: _ctrl,
              onPageChanged: (index) {
                setState(() {
                  isLastPage = (index == 2);
                });
              },
              children: [
                buildPage(image: 'assets/welcome2.png'),
                buildPage(image: 'assets/info2.png'),
                buildPage(image: 'assets/map2.png'),
              ],
            ),

            //this is a page indicator
            Positioned(
              bottom: 80,
              child: SmoothIndicator(
                // controller:_ctrl,
                offset: 10.0, //not sure of this
                size: Size(20.0, 20.0),
                count: 3,
                effect: WormEffect(
                  dotHeight: 10,
                  dotWidth: 10,
                  activeDotColor: Colors.white,
                  dotColor: Colors.white54,
                ),
              ),
            ),

            //buttons
            Positioned(
              bottom: 20,
              child: SizedBox(
                width: 300,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    //        padding: const EdgeInsets.symmetric(  horizontal: 40, vertical: 12),
                    backgroundColor: Color.fromARGB(255, 169, 97, 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () {
                    if (isLastPage) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const SignUpPage()),
                      );
                    } else {
                      _ctrl.nextPage(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  child: Text(
                    isLastPage ? 'Get Started' : 'Next',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget buildPage({required String image}) {
  return SizedBox(child: Image.asset(image, fit: BoxFit.cover));
}

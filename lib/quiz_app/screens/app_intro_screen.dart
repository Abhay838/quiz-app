import 'package:flutter/material.dart';
import 'package:quiz_app/quiz_app/screens/user_login.dart';
import 'package:quiz_app/quiz_app/utils/widget/intro_screen_widget.dart';
import 'package:quiz_app/quiz_app/utils/widget/style_theme.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class AppIntroScreen extends StatefulWidget {
  const AppIntroScreen({super.key});

  @override
  State<AppIntroScreen> createState() => _AppIntroScreenState();
}

class _AppIntroScreenState extends State<AppIntroScreen> {
  int activeIndex = 0;
  PageController controller = PageController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            //
            // Align(
            //   alignment: Alignment.topRight,
            //   child: TextButton(
            //     onPressed: () {
            //       Navigator.push(context, MaterialPageRoute(builder: (context) => UserLogin()));
            //     },
            //     child: buttonText(text: "Next"),
            //   ),
            // ),
            const SizedBox(height: 40,),
            Expanded(
              child: PageView(
                onPageChanged: (value) {
                  setState(() {
                    activeIndex = value;
                  });
                },
                controller: controller,
                children: [
                  IntroScreenWidget(
                    image: "assets/intro1.png",
                    title: "Welcome",
                    description: "Welcome to QUIZ app, your trusted\n partner for guide and help you in your studies\n journey",
                  ),
                  IntroScreenWidget(
                    image: "assets/intro2.png",
                    title: "Educational Resources",
                    description:
                        "This app will provide tracking tools to help\n user monitor their studies and\n"
                        "postpartum progress, including knowledge\n ",
                  ),
                  IntroScreenWidget(
                    image: "assets/intro3.png",
                    title: "Community Support",
                    description:
                        "This app will provide tracking tools to help\n user monitor their studies and\n"
                        "postpartum progress, including knowledge\n tracking, saving your time",
                  ),
                ],
              ),
            ),
            Row(
              //
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(),
                SmoothPageIndicator(
                  effect: SwapEffect(radius: 40),
                  controller: controller,
                  count: 3,
                  onDotClicked: (index) {
                    setState(() {
                      activeIndex = index;
                    });
                  },
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => UserLogin()));
                  },
                  child: buttonText(text: "Skip"),
                ),

                //
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

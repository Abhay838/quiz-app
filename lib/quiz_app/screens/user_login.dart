import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:quiz_app/quiz_app/services/auth_services.dart';
import 'package:quiz_app/quiz_app/utils/widget/style_theme.dart';

class UserLogin extends StatefulWidget {
  const UserLogin({super.key});

  @override
  State<UserLogin> createState() => _UserLoginState();
}

class _UserLoginState extends State<UserLogin> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          //
          children: [
            Image.asset('assets/logo.png'), titleText(text: "Login to QUIZ app"),
            const SizedBox(height: 40),
            GetBuilder<AuthServices>(
              builder: (controller) {
                return IconButton(
                  onPressed: () {
                    controller.signInWithGoogle(context: context);
                  },
                  icon:
                      controller.isLoading
                          ? SizedBox(
                            width: 100,
                            height: 60,
                            child: LoadingIndicator(
                              strokeWidth: 1,
                              indicatorType: Indicator.lineScale,
                              colors: [Colors.red, Colors.orange, Colors.yellow, Colors.green, Colors.blue, Colors.indigo, Colors.purple],
                            ),
                          )
                          : Container(
                            height: 50,
                            width: 300,
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.black, width: 0.8)),

                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset('assets/google.png', height: 20, width: 20),
                                const SizedBox(width: 5),
                                Text("Sign up with Google", style: GoogleFonts.abel(fontSize: 14, color: Colors.black, fontWeight: FontWeight.w600)),
                                //
                              ],
                            ),
                          ),
                );
              },
            ),
            //
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quiz_app/quiz_app/screens/app_intro_screen.dart';
import 'package:quiz_app/quiz_app/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    whereToNavigate();
    super.initState();
  }

  Future<void> whereToNavigate() async {
    bool isLogging = false;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    isLogging = prefs.getBool('isLogging') ?? false;
    Future.delayed(Duration(seconds: 3), () {
      if (isLogging == false) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => AppIntroScreen()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomeScreen()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff6d5ce1),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset("assets/logo.png"),
          Text("Quiz App", style: GoogleFonts.roboto(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 40),

          //
        ],
      ),
    );
  }
}

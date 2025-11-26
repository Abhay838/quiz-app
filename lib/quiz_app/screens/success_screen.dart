import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:quiz_app/quiz_app/services/firestore_services.dart';
import 'package:quiz_app/quiz_app/utils/color_constant.dart';

class SuccessScreen extends StatefulWidget {
  final String subjectName;
  final String subjectId;
  final int time;
  final int correctAnswers;
  final int totalQuestions;

  const SuccessScreen({super.key, required this.correctAnswers, required this.totalQuestions, required this.subjectName, required this.subjectId, required this.time});

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen> {
  String animationPath = "";
  double percentage = 0;

  void onSave({required String subjectId, required String subjectName, required int timeTakenSeconds}) {
    Get.find<FireStoreServices>().saveQuizResult(subjectId: subjectId, subjectName: subjectName, percentage: percentage.round(), timeTakenSeconds: timeTakenSeconds);

    Navigator.pop(context);
  }

  Widget checkNumber({required String subjectId, required String subjectName, required int timeTakenSeconds}) {
    percentage = (widget.correctAnswers / widget.totalQuestions) * 100;
    if (percentage >= 80) {
      animationPath = 'assets/lottie/success.json';
      return Column(
        children: [
          Stack(
            children: [
              Center(child: Container(height: 300, padding: EdgeInsets.all(0), child: Lottie.asset(animationPath, fit: BoxFit.cover, height: 300))),
              Align(alignment: Alignment.bottomCenter, child: Padding(padding: const EdgeInsets.only(top: 100), child: Image.asset('assets/cup.png', height: 200))),
              //
            ],
          ),
          SizedBox(height: 20),

          myText(text: 'Congratulations!\nYou Successful Passed\nChallenge', fontSize: 24, fontWeight: FontWeight.bold),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              myText(text: 'You got', fontSize: 18),
              Text(
                ' ${widget.correctAnswers}/${widget.totalQuestions} ',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.yellow),
              ),
              myText(text: 'Question correct!', fontSize: 18),
            ],
          ),
          SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              myText(text: 'Your percentage', fontSize: 17, fontWeight: FontWeight.w400),
              Text(' ${percentage.round()}% !', textAlign: TextAlign.center, style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.yellow)),
            ],
          ),
          const SizedBox(height: 40),
          SizedBox(
            height: 55,
            width: 150,
            child: ElevatedButton(
              onPressed: () {
                onSave(subjectId: subjectId, subjectName: subjectName, timeTakenSeconds: timeTakenSeconds);
              },
              child: Text("Next", style: GoogleFonts.kadwa(fontSize: 20, fontWeight: FontWeight.bold, color: backgroundColor)),
            ),
          ),

          //
        ],
      );
    } else if (percentage >= 50) {
      animationPath = 'assets/lottie/average.json';
      return Column(
        children: [
          Lottie.asset(animationPath),
          SizedBox(height: 20),
          myText(text: 'Congratulations!\nYou Successful Passed\nChallenge', fontSize: 24, fontWeight: FontWeight.bold),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              myText(text: 'You got', fontSize: 18),
              Text(
                ' ${widget.correctAnswers}/${widget.totalQuestions} ',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.yellow),
              ),
              myText(text: 'Question correct!', fontSize: 18),
            ],
          ),
          SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              myText(text: 'Your percentage', fontSize: 17, fontWeight: FontWeight.w400),
              Text(' ${percentage.round()}% !', textAlign: TextAlign.center, style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.yellow)),
            ],
          ),
          const SizedBox(height: 40),
          SizedBox(
            height: 55,
            width: 150,
            child: ElevatedButton(
              onPressed: () {
                onSave(subjectId: subjectId, subjectName: subjectName, timeTakenSeconds: timeTakenSeconds);
              },
              child: Text("Next", style: GoogleFonts.kadwa(fontSize: 20, fontWeight: FontWeight.bold, color: backgroundColor)),
            ),
          ),

          //
        ],
      );
    } else {
      animationPath = 'assets/lottie/failed.json';
      return Column(
        children: [
          Lottie.asset(animationPath),

          myText(text: 'Failed!\nYou Unsuccessful failed\nChallenge', fontSize: 24, fontWeight: FontWeight.bold),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              myText(text: 'You got', fontSize: 18),
              Text(
                ' ${widget.correctAnswers}/${widget.totalQuestions} ',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.red),
              ),
              myText(text: 'Question correct!', fontSize: 18),
            ],
          ),
          SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              myText(text: 'Your percentage', fontSize: 17, fontWeight: FontWeight.w400),
              Text(' ${percentage.round()}% !', textAlign: TextAlign.center, style: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.red)),
            ],
          ),
          const SizedBox(height: 40),
          SizedBox(
            height: 55,
            width: 150,
            child: ElevatedButton(
              onPressed: () {
                onSave(subjectId: subjectId, subjectName: subjectName, timeTakenSeconds: timeTakenSeconds);
              },
              child: Text("Next", style: GoogleFonts.kadwa(fontSize: 20, fontWeight: FontWeight.bold, color: backgroundColor)),
            ),
          ),

          //
        ],
      );
    }
  }

  @override
  void initState() {
    //checkNumber();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(child: checkNumber(subjectId: widget.subjectId, subjectName: widget.subjectName, timeTakenSeconds: widget.time)),
    );
  }

  Widget myText({required String text, double? fontSize, FontWeight? fontWeight, Color? color}) {
    return Text(text, textAlign: TextAlign.center, style: GoogleFonts.roboto(fontSize: fontSize ?? 18, fontWeight: fontWeight ?? FontWeight.w500, color: color ?? Colors.white));
  }
}

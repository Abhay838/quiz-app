import 'dart:async';

import 'package:easy_stepper/easy_stepper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quiz_app/quiz_app/screens/success_screen.dart';
import 'package:quiz_app/quiz_app/utils/color_constant.dart';

import '../services/firestore_services.dart';

class QuestionScreen extends StatefulWidget {
  final String subjectId;
  final String subjectName;

  const QuestionScreen({super.key, required this.subjectId, required this.subjectName});

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  int remainingSeconds = 300;
  Timer? timer;
  int currentQuestionIndex = 0;
  int correctAnswerCount = 0;
  bool correctAnswer = false;
  String option = '';
  //List of color
  List<Color> stepColors = [];
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = Get.find<FireStoreServices>();
      Get.find<FireStoreServices>().fetchQuestionApi(subjectId: widget.subjectId).then((_) {
        setState(() {
          stepColors = List.filled(controller.questionList.length, Colors.grey);
        });
      });
    });
    startTimer();
    super.initState();
  }

  void nextQuestion({required int totalQuestion}) {
    if (currentQuestionIndex < totalQuestion - 1) {
      setState(() {
        currentQuestionIndex++;
        option = '';
      });
    } else {
      // Quiz completed
      int time = 300 - remainingSeconds;

      Get.find<FireStoreServices>().updateTheCompletion(subjectId: widget.subjectId);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (context) =>
                  SuccessScreen(correctAnswers: correctAnswerCount, totalQuestions: totalQuestion, subjectName: widget.subjectName, subjectId: widget.subjectId, time: time),
        ),
      );
    }
  }

  void submitAnswer({required Map<String, dynamic> data, required int totalQuestion}) {
    setState(() {
      if (option == data['correct_answer']) {
        stepColors[currentQuestionIndex] = Colors.green; // for correct
        correctAnswerCount++;
      } else {
        stepColors[currentQuestionIndex] = Colors.red; // for incorrect
      }
      nextQuestion(totalQuestion: totalQuestion);
    });
  }

  void skipQuestion({required int totalQuestion}) {
    setState(() {
      stepColors[currentQuestionIndex] = Colors.grey; // Skipped
      nextQuestion(totalQuestion: totalQuestion);
    });
  }

  void startTimer() {
    timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        setState(() {
          remainingSeconds--;
        });
      } else {
        timer.cancel();
        Get.snackbar(
          mainButton: TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("OK"),
          ),
          snackPosition: SnackPosition.TOP,
          colorText: Colors.black,
          "Time's Up!",
          "Your time for answering the questions has ended.",
        );
      }
    });
  }

  //time format
  String formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return "$minutes:${secs.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: backgroundColor,
        title: Text("Quiz : ${widget.subjectName}", style: GoogleFonts.abel(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        actions: [Text(formatTime(remainingSeconds), style: GoogleFonts.abel(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)), SizedBox(width: 15)],
      ),
      body: GetBuilder<FireStoreServices>(
        builder: (controller) {
          final totalQuestion = controller.questionList.length;
          if (controller.questionList.isEmpty) {
            return Center(child: CircularProgressIndicator());
          }
          return ListView.builder(
            itemCount: 1,
            shrinkWrap: true,
            itemBuilder: (context, index) {
              final data = controller.questionList[currentQuestionIndex];
              return Column(
                children: [
                  EasyStepper(
                    //
                    finishedStepTextColor: Colors.green,
                    // finishedStepBackgroundColor: correctAnswer ? Colors.green : Colors.red,
                    //
                    activeStep: currentQuestionIndex,
                    steps:
                        stepColors.isEmpty
                            ? []
                            : List.generate(totalQuestion, (index) {
                              return EasyStep(
                                //finishIcon: Icon(Icons.home),
                                customStep: CircleAvatar(
                                  //
                                  radius: 10,
                                  backgroundColor: stepColors[index],
                                  //  child: correctAnswer ? Icon(Icons.more_horiz_outlined) : Icon(Icons.check),
                                ),
                                title: (index + 1).toString(),
                              );
                            }),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 28, right: 10),
                    child: Row(
                      children: [
                        //  Text('${index + 1}) '),
                        Expanded(child: Text(data['question'].toString(), style: GoogleFonts.abel(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black))),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: 1,
                      itemBuilder: (context, index) {
                        final data = controller.questionList[currentQuestionIndex];
                        return Column(
                          children: [
                            for (var optionKey in ['a', 'b', 'c', 'd'])
                              RadioListTile(
                                title: Text(data[optionKey].toString()),
                                value: optionKey,
                                groupValue: option,
                                onChanged: (value) {
                                  setState(() {
                                    option = value!;
                                  });
                                },
                              ),
                          ],
                        );
                      },
                    ),
                  ),

                  //submit button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () {
                            skipQuestion(totalQuestion: totalQuestion);
                          },
                          child: Text(
                            currentQuestionIndex == totalQuestion - 1 ? "" : "Skip",
                            style: GoogleFonts.roboto(fontSize: 15, fontWeight: FontWeight.bold, color: backgroundColor),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 10, bottom: 10),
                          child: SizedBox(
                            height: 45,
                            width: 150,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: backgroundColor),
                              onPressed: () {
                                if (option.isNotEmpty) {
                                  submitAnswer(data: data, totalQuestion: totalQuestion);
                                }
                              },
                              child: Text(
                                currentQuestionIndex == totalQuestion - 1 ? "Finish" : "Submit",
                                style: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

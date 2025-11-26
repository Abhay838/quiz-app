import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class FireStoreServices extends GetxController implements GetxService {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  //fetch subject from cloud
  List<Map<String, dynamic>> subjectList = [];
  List<Map<String, dynamic>> questionList = [];
  List<Map<String, dynamic>> leaderBoardList = [];

  bool isLoading = false;

  //subject api
  Future<void> fetchSubjectApi() async {
    isLoading = true;
    update();
    try {
      QuerySnapshot snapshot = await db.collection('subject').get();
      subjectList.clear();
      subjectList = snapshot.docs.map((e) => e.data() as Map<String, dynamic>).toList();
    } on FirebaseException catch (e) {
      log('Failed $e');
    }
    isLoading = false;
    update();
  }

  //update the completion
  Future<void> updateTheCompletion({required String subjectId}) async {
    try {
      final FirebaseFirestore firestore = FirebaseFirestore.instance;

      await firestore.collection('subject').doc(subjectId).update({
        'completed': 'completed', // Change from "pending" to "completed"
      });

      log("Quiz for subject $subjectId marked as completed!");
      Get.snackbar("Success", "Quiz marked as completed!");
    } catch (e) {
      log("Error updating subject completion: $e");
      Get.snackbar("Error", "Failed to update subject completion");
    }
    update();
  }

  //question Api
  Future<void> fetchQuestionApi({required String subjectId}) async {
    try {
      QuerySnapshot snapshot = await db.collection('question').where('subject_id', isEqualTo: subjectId).get();
      questionList.clear();
      questionList = snapshot.docs.map((e) => e.data() as Map<String, dynamic>).toList();

      log("Question ${questionList}");
    } on FirebaseException catch (e) {
      log('Failed $e');
    }
    update();
  }

  //save quiz
  Future<void> saveQuizResult({required String subjectId, required String subjectName, required int percentage, required int timeTakenSeconds}) async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final FirebaseAuth auth = FirebaseAuth.instance;

    final User? user = auth.currentUser; // Get current user
    if (user == null) {
      Get.snackbar("Error", "User not logged in!");
      return;
    }

    // **Format Time Taken**
    String formattedTime = "${timeTakenSeconds ~/ 60} min ${timeTakenSeconds % 60} sec";
    String docId = "${DateTime.now()}";

    // **Save Data in Firestore**
    await firestore.collection('quiz_results').doc(docId).set({
      'subject_id': subjectId,
      'user_name': user.displayName,
      'user_photo': user.photoURL,
      'uid': user.uid,
      'subject_name': subjectName,
      'percentage': percentage,
      'timeTaken': formattedTime,
      'timestamp': FieldValue.serverTimestamp(),

      //
    });

    Get.snackbar("Success", "Quiz result saved successfully!");
  }

  //Get leaderboard Data
  Future<void> getLeaderBoardApi() async {
    try {
      QuerySnapshot snapshot = await db.collection('quiz_results').orderBy('percentage', descending: true).get();
      leaderBoardList = snapshot.docs.map((e) => e.data() as Map<String, dynamic>).toList();
    } on FirebaseException catch (e) {
      log('Failed $e');
    }
    update();
  }

  //
}

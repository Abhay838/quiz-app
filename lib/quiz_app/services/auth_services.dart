import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:quiz_app/quiz_app/screens/home_screen.dart';
import 'package:quiz_app/quiz_app/screens/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthServices extends GetxController implements GetxService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final GoogleSignIn googleSignIn = GoogleSignIn();
  bool isLoading = false;

  //Google sign in
  Future<User?> signInWithGoogle({required BuildContext context}) async {
    isLoading = true;
    update();
    try {
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(accessToken: googleAuth.idToken, idToken: googleAuth.idToken);

      final UserCredential userCredential = await auth.signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user != null) {
        // Store user details in SharedPreferences
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLogging', true);
        await prefs.setString('uid', user.uid);
        await prefs.setString('displayName', user.displayName ?? '');
        await prefs.setString('email', user.email ?? '');
        await prefs.setString('photoURL', user.photoURL ?? '');
        log("UserPhoto1 ${user.photoURL}");

        await prefs.setString('providerId', user.providerData.first.providerId);
        saveUser(user: user);
        update();

        log('UserID: $user');
        Get.snackbar('Login Successfully', "Your account has been created");

        // Navigate to HomeScreen after saving data
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomeScreen()));
      }

      return user;
    } on FirebaseException catch (e) {
      log("Failed $e");
      Get.snackbar('Failed', e.toString());
      // throw Exception("Failed $e");
    }
    isLoading = false;
    update();
    return null;
  }

  //save user to firestore
  Future<void> saveUser({required User user}) async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    final DocumentReference userDoc = firestore.collection('users').doc(user.uid);

    //check if user already exists
    final existUser = await userDoc.get();

    if (!existUser.exists) {
      //save user detail
      await userDoc.set({
        'uid': user.uid,
        'username': user.displayName ?? "No Name",
        'email': user.email ?? "No Email",
        'profilePic': user.photoURL ?? "",
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  //Sign out
  Future<void> signOut({required BuildContext context}) async {
    isLoading = true;
    update();
    await googleSignIn.signOut();
    await auth.signOut();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('isLogging', false);
    await prefs.clear();
    Navigator.push(context, MaterialPageRoute(builder: (context) => SplashScreen()));
    isLoading = false;
    update();
  }
}

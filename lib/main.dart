import 'dart:developer';

import 'package:app_links/app_links.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:quiz_app/firebase_options.dart';
import 'package:quiz_app/quiz_app/initialization/get_initializations.dart';
import 'package:quiz_app/quiz_app/screens/home_screen.dart';
import 'package:quiz_app/quiz_app/screens/leader_board_screen.dart';
import 'package:quiz_app/quiz_app/screens/splash_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  GetInitializations.init();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppLinks appLinks;

  @override
  void initState() {
    initDeepLink();
    super.initState();
  }

  Future<void> initDeepLink() async {
    appLinks = AppLinks();

    //handle when app start from deep link (cold start)
    appLinks.getInitialLink().then((value) {
      if (value != null) {
        handleDeepLink(deepLink: value);
      }
    });

    //App is in foreground
    appLinks.uriLinkStream.listen((event) {
      handleDeepLink(deepLink: event);
    });
  }

  void handleDeepLink({required Uri deepLink}) {
    log('AppLink $deepLink}');

    String path = deepLink.path;

    switch (path) {
      case "/home":
        navigatorKey.currentState?.pushNamedAndRemoveUntil('/home', (route) => false);
        break;
      case "/leaderboard":
        navigatorKey.currentState?.pushNamedAndRemoveUntil('/leaderboard', (route) => false);
        break;
      default:
        navigatorKey.currentState?.pushNamedAndRemoveUntil('/', (route) => false);
    }
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      navigatorKey: navigatorKey,

      debugShowCheckedModeBanner: false,
      title: 'Quiz App',

      //home: SplashScreen(),
      initialRoute: '/',
      routes: {'/': (context) => SplashScreen(), '/home': (context) => HomeScreen(), '/leaderboard': (context) => LeaderBoardScreen()},

      //
    );
  }
}

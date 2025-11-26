import 'dart:developer';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:quiz_app/quiz_app/screens/leader_board_screen.dart';
import 'package:quiz_app/quiz_app/screens/question_screen.dart';
import 'package:quiz_app/quiz_app/services/auth_services.dart';
import 'package:quiz_app/quiz_app/services/firestore_services.dart';
import 'package:quiz_app/quiz_app/utils/color_constant.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int activeIndex = 0;
  final CarouselSliderController carouselController = CarouselSliderController();

  String displayName = "";
  String email = "";
  String photoURL = "";
  String uid = "";

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<FireStoreServices>().fetchSubjectApi();
    });
    loadUserData();
    super.initState();
  }

  // Retrieve user data from SharedPreferences
  Future<void> loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      displayName = prefs.getString('displayName') ?? "No Name";
      email = prefs.getString('email') ?? "No Email";
      photoURL = prefs.getString('photoURL') ?? "";
      uid = prefs.getString('uid') ?? "";
      log('UserPhoto2 $photoURL');
    });
  }

  List<String> imageList = ['assets/slider_image/geography.png', 'assets/slider_image/history.png', 'assets/slider_image/maths.png', 'assets/slider_image/science.png'];
  Widget myImage({required String image}) {
    // Extract Google Drive link and convert to the direct image URL
    String imageUrl = image;
    if (imageUrl.contains("drive.google.com")) {
      // Extract the file ID from the Google Drive link
      String fileId = imageUrl.split('/d/')[1].split('/')[0];
      imageUrl = 'https://drive.google.com/uc?id=$fileId'; // Direct image URL
    }
    return Image.network(imageUrl, fit: BoxFit.fitWidth, width: 170);
  }

  void showCompletedDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: Lottie.asset('assets/lottie/completed.json', height: 100, width: 100),
          title: Text("You've completed this quiz", textAlign: TextAlign.center, style: GoogleFonts.abel(fontSize: 22, color: Colors.black, fontWeight: FontWeight.bold)),
          content: Text(
            "Lets keep testing your knowledge by\n playing more quizzes",
            textAlign: TextAlign.center,
            style: GoogleFonts.abel(fontSize: 15, color: Colors.black, fontWeight: FontWeight.w500),
          ),
          //
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              currentAccountPicture: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(photoURL)),
              currentAccountPictureSize: Size.square(65),
              accountName: Text(displayName, style: GoogleFonts.abel(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
              accountEmail: Text(email, style: GoogleFonts.abel(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w500)),
            ),
            ListTile(
              title: Text("Leader board"),
              trailing: IconButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => LeaderBoardScreen()));
                },
                icon: Icon(Icons.leaderboard_rounded, color: Colors.green),
              ),
            ),
            GetBuilder<AuthServices>(
              builder: (controller) {
                return ListTile(
                  title: Text("Logout"),
                  trailing: IconButton(
                    onPressed: () {
                      controller.signOut(context: context);
                    },
                    icon: Icon(Icons.logout, color: Colors.red),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: backgroundColor,
        title: Text("Welcome ${displayName.split(" ")[0]}", style: GoogleFonts.abel(fontSize: 21, color: Colors.white, fontWeight: FontWeight.w600)),
        actions: [ClipRRect(borderRadius: BorderRadius.circular(30), child: Image.network(photoURL, height: 35, width: 35)), const SizedBox(width: 10)],
        //
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Get.find<FireStoreServices>().fetchSubjectApi();
        },
        child: Column(
          children: [
            //
            const SizedBox(height: 10),
            CarouselSlider.builder(
              carouselController: carouselController,
              itemCount: imageList.length,
              itemBuilder: (context, index, realIndex) {
                return ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(imageList[index].toString(), width: 340, fit: BoxFit.cover));
              },
              options: CarouselOptions(
                viewportFraction: 0.8,
                autoPlay: true,
                reverse: true,
                enlargeCenterPage: true,
                onPageChanged: (index, reason) {
                  setState(() {
                    activeIndex = index;
                  });
                },
              ),
            ),
            const SizedBox(height: 10),
            AnimatedSmoothIndicator(
              effect: WormEffect(spacing: 12, radius: 10, dotWidth: 10, dotHeight: 10, type: WormType.thin),
              activeIndex: activeIndex,
              count: imageList.length,
            ),
            const SizedBox(height: 30),
            Expanded(
              child: GetBuilder<FireStoreServices>(
                builder: (controller) {
                  if (controller.isLoading) {
                    return Center(child: CircularProgressIndicator());
                  } else {
                    return GridView.builder(
                      shrinkWrap: true,
                      itemCount: controller.subjectList.length,
                      itemBuilder: (context, index) {
                        final data = controller.subjectList[index];

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: GestureDetector(
                            onTap: () {
                              if (data['completed'] == 'completed') {
                                showCompletedDialog();
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => QuestionScreen(subjectId: data['subjectId'].toString(), subjectName: data['name'].toString())),
                                );
                              }
                            },
                            child: Stack(
                              children: [
                                ClipRRect(borderRadius: BorderRadius.circular(20), child: myImage(image: data['image'])),
                                if (data['completed'] == 'completed')
                                  Positioned(
                                    right: 0,
                                    child: Container(
                                      padding: EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: backgroundColor,
                                        borderRadius: BorderRadius.only(topRight: Radius.circular(20), bottomLeft: Radius.circular(10)),
                                        //
                                      ),
                                      child: Icon(Icons.bookmark_added, color: Colors.green, size: 25),
                                    ),
                                  ),
                                Positioned(
                                  bottom: 0,
                                  // left: 10,
                                  child: Container(
                                    height: 50,
                                    width: 160,
                                    decoration: BoxDecoration(
                                      color: Colors.black38,
                                      borderRadius: BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 10, left: 5),
                                      child: Row(
                                        children: [Text(data['name'].toString(), style: GoogleFonts.abel(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold))],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        childAspectRatio: 1.4,
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        //
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

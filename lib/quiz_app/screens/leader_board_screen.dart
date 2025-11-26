import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quiz_app/quiz_app/services/firestore_services.dart';

import '../utils/color_constant.dart';

class LeaderBoardScreen extends StatefulWidget {
  const LeaderBoardScreen({super.key});

  @override
  State<LeaderBoardScreen> createState() => _LeaderBoardScreenState();
}

class _LeaderBoardScreenState extends State<LeaderBoardScreen> {
  @override
  void initState() {
    WidgetsFlutterBinding.ensureInitialized().addPostFrameCallback((timeStamp) {
      Get.find<FireStoreServices>().getLeaderBoardApi();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: backgroundColor,
        title: Text("Leader Board", style: GoogleFonts.abel(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        // actions: [Text(formatTime(remainingSeconds), style: GoogleFonts.abel(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)), SizedBox(width: 15)],
      ),
      body: GetBuilder<FireStoreServices>(
        builder: (controller) {
          final data = controller.leaderBoardList.length;
          if (controller.leaderBoardList.isEmpty) {
            return Center(child: CircularProgressIndicator());
          }
          return ListView.builder(
            itemCount: data,
            shrinkWrap: true,
            itemBuilder: (context, index) {
              final scoreData = controller.leaderBoardList[index];
              return Column(
                children: [
                  Card(
                    elevation: 3,
                    margin: EdgeInsets.all(10),
                    child: ListTile(
                      leading: Text('${index + 1}', style: GoogleFonts.agbalumo(fontWeight: FontWeight.w400, fontSize: 25)),
                      title: Text("Subject: ${scoreData['subject_name']}"),
                      subtitle: Text("Score: ${scoreData['percentage']}% ", style: GoogleFonts.abel(fontWeight: FontWeight.bold, fontSize: 14)),
                      trailing: ClipRRect(borderRadius: BorderRadius.circular(30), child: Image.network(scoreData["user_photo"])),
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

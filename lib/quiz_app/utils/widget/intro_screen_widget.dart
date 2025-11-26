import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class IntroScreenWidget extends StatelessWidget {
  final String image;
  final String title;
  final String description;
  const IntroScreenWidget({super.key, required this.image, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(image),
        Text(title, style: GoogleFonts.abel(fontSize: 25, fontWeight: FontWeight.bold)),
        Text(description, textAlign: TextAlign.center, style: GoogleFonts.abel(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

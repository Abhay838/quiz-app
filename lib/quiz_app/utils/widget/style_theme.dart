import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

Widget buttonText({required String text}) {
  return Text(text, style: GoogleFonts.roboto(fontSize: 17, color: Colors.black, fontWeight: FontWeight.bold));
}

Widget titleText({required String text}) {
  return Text(text, style: GoogleFonts.abel(fontSize: 22, color: Colors.black, fontWeight: FontWeight.bold));
}

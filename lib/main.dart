import 'package:fast_express/home_screen.dart';

import 'package:flutter/material.dart';

void main() {
  // Initialize Firebase
  runApp(
    MaterialApp(
      title: 'HICS',
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    ),
  );
}

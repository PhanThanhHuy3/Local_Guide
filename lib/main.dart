import 'package:flutter/material.dart';
import 'screens/onboarding_screen.dart'; // Import màn hình bạn vừa tạo

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: OnboardingScreen(), // Gọi màn hình từ file kia
    );
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'screens/lsa_verification_screen.dart';

void main() {
  runApp(const HabotConnectApp());
}

class HabotConnectApp extends StatelessWidget {
  const HabotConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'HabotConnect LSA Verification',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: const LsaVerificationScreen(),
    );
  }
}

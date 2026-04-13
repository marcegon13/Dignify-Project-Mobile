import 'package:flutter/material.dart';
import 'package:dignify/widgets/design_system.dart';
import 'package:dignify/widgets/main_navigation.dart';

void main() {
  runApp(const DignifyApp());
}

class DignifyApp extends StatelessWidget {
  const DignifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dignify',
      debugShowCheckedModeBanner: false,
      theme: DignifyTheme.darkTheme,
      home: const MainNavigation(),
    );
  }
}

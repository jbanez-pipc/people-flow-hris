import 'package:flutter/material.dart';

import 'app.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const PeopleFlowMaterialApp());
}

class PeopleFlowMaterialApp extends StatelessWidget {
  const PeopleFlowMaterialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PeopleFlow HRIS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const PeopleFlowApp(),
    );
  }
}

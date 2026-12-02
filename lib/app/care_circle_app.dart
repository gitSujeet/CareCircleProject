import 'package:flutter/material.dart';

import 'care_circle_shell.dart';
import 'theme/app_theme.dart';

class CareCircleApp extends StatelessWidget {
  const CareCircleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'CareCircle',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: const CareCircleShell(),
  );
}

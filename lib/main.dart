import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/care_circle_app.dart';

void main() => runApp(const MyApp());

// Keep MyApp as the stable test and app entry point.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) =>
      const ProviderScope(child: CareCircleApp());
}

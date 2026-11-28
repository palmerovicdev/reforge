import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/di/injector.dart';

import 'app/app.dart';

void main() async {
  // 1. Configure dependency injection
  configureDependencyInjection();

  runApp(const App());
}

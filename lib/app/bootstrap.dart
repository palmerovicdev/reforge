import 'package:flutter/widgets.dart';
import 'package:reforge/app/di/injector.dart';

Future<void> bootstrap() async {

  WidgetsFlutterBinding.ensureInitialized();

  // 1. Configure dependency injection
  configureDependencyInjection();

}

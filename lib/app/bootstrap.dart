import 'package:flutter/widgets.dart';
import 'package:reforge/app/di/injector.dart';
import 'package:reforge/core/database/app_database.dart';

Future<void> bootstrap() async {

  WidgetsFlutterBinding.ensureInitialized();

  // 1. Configure dependency injection
  configureDependencyInjection();

  // 2. Initialize database
  getIt.registerSingleton(AppDatabase());
}

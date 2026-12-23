import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:reforge/app/di/injector.config.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit()
void configureDependencyInjection() => getIt.init();

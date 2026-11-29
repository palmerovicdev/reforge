import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/di/injector.dart';
import 'package:reforge/shared/features/theme/presentation/cubit/theme_cubit.dart';

import 'app/app.dart';

void main() async {
  // 1. Configure dependency injection
  configureDependencyInjection();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => getIt<ThemeCubit>()),
      ],
      child: const App(),
    ),
  );
}

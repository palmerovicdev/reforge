import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/route/router.dart';
import 'package:reforge/shared/features/theme/presentation/cubit/theme_cubit.dart';

class HomeRoute extends AppRoute {
  @override
  String get name => 'home';

  @override
  String get path => '/';

  @override
  Page page(BuildContext context, GoRouterState state) {
    final i = context.select<ThemeCubit, ThemeMode>(
      (cubit) => cubit.state.themeMode,
    );
    return MaterialPage(
      key: state.pageKey,
      name: name,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Home'),
        ),
        body: Container(),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            var mode =
                ThemeMode.values[(i.index + 1) % ThemeMode.values.length];
            context.read<ThemeCubit>().changeTheme(mode);
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

final homeRoute = HomeRoute();

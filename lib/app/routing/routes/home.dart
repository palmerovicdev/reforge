import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/routing/app_router.dart';
import 'package:reforge/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:reforge/features/theme/presentation/cubit/theme_state.dart';

class HomeRoute extends AppRoute {
  @override
  String get name => 'home';

  @override
  String get path => '/';

  @override
  Page page(BuildContext context, GoRouterState state) {
    final st = context.select<ThemeCubit, ThemeState>(
      (cubit) => cubit.state,
    );
    return MaterialPage(
      key: state.pageKey,
      name: name,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Home'),
        ),
        body: Container(),
        floatingActionButton: Row(
          spacing: 8,
          children: [
            FloatingActionButton(
              onPressed: () {
                var mode = ThemeMode
                    .values[(st.themeMode.index + 1) % ThemeMode.values.length];
                context.read<ThemeCubit>().changeTheme(
                  st.copyWith(themeMode: mode),
                );
              },
              child: const Icon(Icons.add),
            ),
            FloatingActionButton(
              onPressed: () {
                var mode = ThemeMode
                    .values[(st.themeMode.index + 1) % ThemeMode.values.length];
                context.read<ThemeCubit>().changeTheme(
                  st.copyWith(themeMode: mode),
                  shouldSync: true,
                );
              },
              child: const Icon(Icons.save),
            ),
          ],
        ),
      ),
    );
  }
}

final homeRoute = HomeRoute();

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/features/theme/presentation/cubit/app_theme_cubit.dart';
import 'package:reforge/features/theme/presentation/cubit/app_theme_state.dart';

class HomePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.select<AppThemeCubit, AppThemeState>(
      (cubit) => cubit.state,
    );
    final theme = st.themeState.dataLastOrDef;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
      ),
      body: Container(),
      floatingActionButton: Row(
        spacing: 8,
        children: [
          FloatingActionButton(
            onPressed: () {
              var mode =
                  ThemeMode.values[(theme.themeMode.index + 1) %
                      ThemeMode.values.length];
              context.read<AppThemeCubit>().changeTheme(
                st.withTheme(
                  data: theme.copyWith(
                    themeMode: mode,
                  ),
                ),
              );
            },
            child: const Icon(Icons.add),
          ),
          FloatingActionButton(
            onPressed: () {
              var mode =
                  ThemeMode.values[(theme.themeMode.index + 1) %
                      ThemeMode.values.length];
              context.read<AppThemeCubit>().changeTheme(
                st.withTheme(
                  data: theme.copyWith(
                    themeMode: mode,
                  ),
                ),
                shouldSync: true,
              );
            },
            child: const Icon(Icons.save),
          ),
        ],
      ),
    );
  }
}

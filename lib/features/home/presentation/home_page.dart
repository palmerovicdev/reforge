import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/features/theme/presentation/bloc/app_theme_bloc.dart';
import 'package:reforge/features/theme/presentation/bloc/app_theme_event.dart';
import 'package:reforge/features/theme/presentation/bloc/app_theme_state.dart';

class HomePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.select<AppThemeBloc, AppThemeState>(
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
        mainAxisAlignment: .end,
        children: [
          FloatingActionButton(
            onPressed: () {
              var mode =
                  ThemeMode.values[(theme.themeMode.index + 1) %
                      ThemeMode.values.length];
              context.read<AppThemeBloc>().add(
                ChangeThemeEvent(
                  theme.copyWith(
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
              context.read<AppThemeBloc>().add(
                ChangeThemeEvent(
                  theme.copyWith(
                    themeMode: mode,
                  ),
                  shouldSync: true,
                ),
              );
            },
            child: const Icon(Icons.save),
          ),
        ],
      ),
    );
  }
}

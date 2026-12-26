import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/di/injector.dart';
import 'package:reforge/app/theme/presentation/bloc/app_theme_bloc.dart';
import 'package:reforge/app/theme/presentation/bloc/app_theme_event.dart';
import 'package:reforge/app/theme/presentation/bloc/app_theme_state.dart';
import 'package:reforge/core/diagnostics/diagnostics.dart';
import 'package:reforge/core/l10n/error_tag_l10n.dart';
import 'package:reforge/core/utils/extensions/build_context.dart';

class HomePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.select<AppThemeBloc, AppThemeState>(
      (cubit) => cubit.state,
    );
    final theme = st.themeState.draftOrData;
    getIt<Diagnostics>().log('HomePage');
    return BlocListener<AppThemeBloc, AppThemeState>(
      listenWhen: (previous, current) {
        final error = current.themeState.error;
        return error != null && error != previous.themeState.error;
      },
      listener: (context, state) {
        final error = state.themeState.error!;
        final bloc = context.read<AppThemeBloc>();

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(context.t.messageFor(error.tag)),
              action: bloc.canRetryLastSync
                  ? SnackBarAction(
                      label: context.t.retry,
                      onPressed: () => bloc.add(RetryThemeSyncEvent()),
                    )
                  : null,
            ),
          );
      },
      child: Scaffold(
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
                final mode =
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
                final mode =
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
            FloatingActionButton(
              onPressed: () {
                final bloc = context.read<AppThemeBloc>();
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: const Text('Some Error'),
                      action: SnackBarAction(
                        label: context.t.retry,
                        onPressed: () => bloc.add(RetryThemeSyncEvent()),
                      ),
                    ),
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

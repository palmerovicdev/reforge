import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  new() : super(ThemeState());

  void changeTheme(ThemeMode mode) {
    emit(state.copyWith(themeMode: mode));
  }
}

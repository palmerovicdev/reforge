import 'package:reforge/shared/features/domain/annotations/state_class.dart';

@stateClass
class ThemeState {
  final bool isDarkMode;

  new({required this.isDarkMode});
  
  ThemeState copyWith({bool? isDarkMode}) =>
      ThemeState(isDarkMode: isDarkMode ?? this.isDarkMode);

  @override
  String toString() => 'ThemeState(isDarkMode: $isDarkMode)';

  @override
  int get hashCode => isDarkMode.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ThemeState && other.isDarkMode == isDarkMode;
  }

}
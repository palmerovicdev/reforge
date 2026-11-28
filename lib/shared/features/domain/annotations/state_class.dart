import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';

const stateClass = CompositeAnnotation([
  CopyWith(),
  OverrideEquality(),
  OverrideToString(),
]);
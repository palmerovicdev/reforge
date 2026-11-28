
import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/route/router.dart';

@singleton
class OnboardingRoute extends AppRoute {
  @override
  String get name => 'onboarding';

  @override
  String get path => '/onboarding';

  @override
  Page page(BuildContext context, GoRouterState state) {
    return MaterialPage(
      key: state.pageKey,
      name: name,
      child: const Placeholder(),
    );
  }
}

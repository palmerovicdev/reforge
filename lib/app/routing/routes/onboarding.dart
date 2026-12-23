import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/routing/app_router.dart';

class OnboardingRoute extends AppRoute {
  @override
  String get name => 'onboarding';

  @override
  String get path => '/onboarding';

  @override
  Page<dynamic> page(BuildContext context, GoRouterState state) {
    return MaterialPage(
      key: state.pageKey,
      name: name,
      child: const Placeholder(),
    );
  }
}

final onboardingRoute = OnboardingRoute();

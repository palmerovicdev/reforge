import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'routes/home.dart';
import 'routes/onboarding.dart';


final router = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: homeRoute.path,
  routes: [
    homeRoute.route(),
    onboardingRoute.route()
  ],
);

abstract class AppRoute {
  String get path;
  String get name;
  Page page(BuildContext context, GoRouterState state);

  GoRoute route({
    List<GoRoute> routes = const [],
  }) => GoRoute(
    path: path,
    name: name,
    routes: routes,
    pageBuilder: (context, state) => page(context, state),
  );
}

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

// TODO 2026-11-28, victorpalmero: add navigator observer
// TODO 2026-11-28, victorpalmero: add error page and error builder

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:reforge/app/routing/routes/home.dart';
import 'package:reforge/app/routing/routes/onboarding.dart';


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
  Page<dynamic> page(BuildContext context, GoRouterState state);

  GoRoute route({
    List<GoRoute> routes = const [],
  }) => GoRoute(
    path: path,
    name: name,
    routes: routes,
    pageBuilder: page,
  );
}

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

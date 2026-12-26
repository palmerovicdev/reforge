import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/routing/app_router.dart';
import 'package:reforge/features/home/presentation/pages/home_page.dart';

class HomeRoute extends AppRoute {
  @override
  String get name => 'home';

  @override
  String get path => '/';

  @override
  Page<dynamic> page(BuildContext context, GoRouterState state) {
    return MaterialPage(
      key: state.pageKey,
      name: name,
      child: const HomePage(),
    );
  }
}

final homeRoute = HomeRoute();

import 'package:go_router/go_router.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reforge/app/route/router.dart';

@singleton
class HomeRoute extends AppRoute {
  @override
  String get name => 'home';

  @override
  String get path => '/';

  @override
  Page page(BuildContext context, GoRouterState state) {
    return MaterialPage(
      key: state.pageKey,
      name: name,
      child: const Placeholder(),
    );
  }
}

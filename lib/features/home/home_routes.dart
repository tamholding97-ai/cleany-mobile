import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'presentation/pages/home_page.dart';

/// Home's pages: just the tab today. Add new ones here, never in
/// `app_router.dart`.
final homeRoutes = <RouteBase>[];

/// This feature's tab root, under `app_router.dart`'s `StatefulShellRoute`.
const Widget kHomeTabRoot = HomePage();

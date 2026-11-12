import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/screen.dart';
import '../../../../core/widgets/skeletons.dart';
import '../../domain/entities/catalog.dart';
import '../providers/catalog_providers.dart';

/// A pushed page's catalogue: a skeleton shaped like the page until it's
/// in, the shared error state if it can't load.
class CatalogGate extends ConsumerWidget {
  const CatalogGate({super.key, required this.builder, this.skeleton});

  final Widget Function(BuildContext context, Catalog catalog) builder;

  /// The page's own skeleton (`CatalogSkeletons`); a plain one if null.
  final WidgetBuilder? skeleton;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(catalogProvider)
      .when(
        data: (catalog) => builder(context, catalog),
        loading: () => skeleton?.call(context) ?? const PageSkeleton(),
        error: (e, _) => Screen(
          children: [
            const AppNavBar(),
            Expanded(
              child: AppError(
                error: e,
                onRetry: () => ref.invalidate(catalogProvider),
              ),
            ),
          ],
        ),
      );
}

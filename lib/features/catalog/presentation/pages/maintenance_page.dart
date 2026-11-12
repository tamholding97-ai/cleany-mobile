import 'package:flutter/material.dart';

import 'category_page.dart';

/// The prototype's `MaintenanceAlias` (/maintenance): the old maintenance
/// list is now the Maintenance services category.
class MaintenancePage extends StatelessWidget {
  const MaintenancePage({super.key});

  @override
  Widget build(BuildContext context) => const CategoryPage(id: 'maintenance');
}

import 'package:flutter/material.dart';

import 'notifications_page.dart';

/// `Updates`: offers and news on their own (older links), which is the bell
/// screen opened on that part.
class UpdatesPage extends StatelessWidget {
  const UpdatesPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const NotificationsPage(part: 'updates');
}

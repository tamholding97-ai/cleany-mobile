import 'package:flutter/material.dart';

import '../theme/custom_colors.dart';
import 'screen.dart';

/// Holds a route until its feature screen is built.
class StubPage extends StatelessWidget {
  const StubPage({super.key, required this.name, this.isTabRoot = false});

  final String name;
  final bool isTabRoot;

  @override
  Widget build(BuildContext context) => Screen(
    children: [
      AppNavBar(back: !isTabRoot, title: name, titleAlways: true),
      Expanded(
        child: Center(
          child: Text(name, style: const TextStyle(color: CustomColors.ink3)),
        ),
      ),
    ],
  );
}

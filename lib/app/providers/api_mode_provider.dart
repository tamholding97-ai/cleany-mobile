import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_providers.dart';

/// True when the app talks to the Cleany API (`SAMPLE_DATA=false`), false
/// with the in-memory sample repositories. Screens whose feature has no
/// backend yet read it to hide their entry points instead of showing
/// sample data next to real data.
final useApiProvider = Provider<bool>(
  (ref) => !ref.watch(appConfigProvider).useSampleData,
);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_mode_provider.dart';

/// The owner's decision (15 November): against the API every booking and
/// every Shop order is paid in **cash** while the card gateway is pending.
/// Card on site, card on delivery, online and pay links stay in the code
/// (the sample keeps them) but aren't offered.
final cashOnlyProvider = Provider<bool>((ref) => ref.watch(useApiProvider));

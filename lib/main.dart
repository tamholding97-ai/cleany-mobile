// Default entrypoint for plain `flutter run` (no `-t` target) — loads the
// same `assets/env/default.env` copy as `main_dev.dart`. Use `flutter run -t lib/main_dev.dart`
// (or `_staging`/`_prod`) to be explicit about the environment.
import 'bootstrap.dart';

void main() => bootstrap('assets/env/default.env');

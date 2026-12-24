import 'package:flutter/foundation.dart';

import 'app/app_config.dart';
import 'app/start_app.dart';

// Used when no env file is given. A release build is always production.
void main() => startApp(
  kReleaseMode ? AppConfigurations.production : AppConfigurations.dev,
);

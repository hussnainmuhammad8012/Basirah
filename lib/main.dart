/// App entry point.
///
/// All actual startup work (opening the encrypted database, deciding the
/// first route, re-arming reminders) lives in [AppBootstrapper], wrapped
/// in a [RestartWidget] so a backup restore can force the whole app to
/// re-initialize from scratch afterwards (plan section 7.13, "App
/// restarts database connection").
library;

import 'package:flutter/material.dart';

import 'app/app_bootstrapper.dart';
import 'app/restart_widget.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    RestartWidget(
      builder: (BuildContext context) => const AppBootstrapper(),
    ),
  );
}

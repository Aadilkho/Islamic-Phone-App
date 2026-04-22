import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'services/sakina_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Keep portrait-only — the app is a prayer rug, not a cinema.
  await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);

  final SakinaServices services = await SakinaServices.init();

  runApp(SakinaApp(services: services));
}

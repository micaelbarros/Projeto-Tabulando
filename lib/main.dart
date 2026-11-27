import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app.dart';
import 'data/repositories/progress_repository.dart';
import 'data/services/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  final ProgressRepository progressRepository = ProgressRepository(
    store: SharedPrefsKeyValueStore(),
  );
  await progressRepository.load();

  runApp(TabulandoApp(progressRepository: progressRepository));
}

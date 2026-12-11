import 'package:flutter/widgets.dart';

import 'app.dart';
import 'data/local/app_database.dart';
import 'data/repositories/readlog_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  final repository = ReadlogRepository(database: database);
  await repository.initialize();
  runApp(ReadlogApp(repository: repository));
}

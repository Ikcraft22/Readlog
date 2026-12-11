// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:readlog/app.dart';
import 'package:readlog/data/local/app_database.dart';
import 'package:readlog/data/repositories/readlog_repository.dart';

void main() {
  test('Readlog app root can be created', () async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = ReadlogRepository(database: database);
    final app = ReadlogApp(repository: repository);

    expect(app.repository, same(repository));

    repository.dispose();
    await database.close();
  });
}

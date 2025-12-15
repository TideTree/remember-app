// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import 'package:remember/core/data/training_record.dart';
import 'package:remember/core/storage.dart';
import 'package:remember/main.dart';

class _FakeStorage implements Storage {
  @override
  Box get history => throw UnimplementedError();

  @override
  Box get settings => throw UnimplementedError();

  @override
  Future<void> addRecord(TrainingRecord record) async {}

  @override
  List<TrainingRecord> lastN(int n) => const <TrainingRecord>[];

  @override
  T? getSetting<T>(String key) => null;

  @override
  Future<void> setSetting<T>(String key, T value) async {}

  @override
  Future<void> deleteSetting(String key) async {}
}

void main() {
  testWidgets('App starts on Home page', (WidgetTester tester) async {
    final storage = _FakeStorage();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [storageProvider.overrideWithValue(storage)],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('首页')),
      findsOneWidget,
    );
  });
}

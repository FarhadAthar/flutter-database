import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/models/data_model.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory hiveDirectory;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});

    hiveDirectory = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(hiveDirectory.path);

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(DataModelAdapter());
    }
  });

  setUp(() async {
    if (!Hive.isBoxOpen('dataBox')) {
      await Hive.openBox<DataModel>('dataBox');
    }
  });

  tearDown(() async {
    Get.reset();
    await Hive.box<DataModel>('dataBox').clear();
    await Hive.close();
  });

  tearDownAll(() async {
    if (await hiveDirectory.exists()) {
      await hiveDirectory.delete(recursive: true);
    }
  });

  testWidgets('shows home form actions', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('View Saved Data'), findsOneWidget);
  });

  testWidgets('shows home form actions in landscape', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(690, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('View Saved Data'), findsOneWidget);
  });
}

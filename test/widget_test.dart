import 'dart:io';

import 'package:carlearning/app_shell.dart';
import 'package:carlearning/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// The app depends on path_provider; replace only its platform boundary in this test.
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _TestPathProvider extends PathProviderPlatform {
  _TestPathProvider(this.documentsPath);

  final String documentsPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => documentsPath;
}

void main() {
  testWidgets('Loads the bundled bank and opens the existing study tabs', (
    WidgetTester tester,
  ) async {
    final originalPlatform = PathProviderPlatform.instance;
    final temporaryRoot =
        Platform.environment['RUNNER_TEMP'] ?? Directory.systemTemp.path;
    final documents = await tester.runAsync(
      () => Directory(temporaryRoot).createTemp('carlearning-smoke-'),
    );
    expect(documents, isNotNull);
    PathProviderPlatform.instance = _TestPathProvider(documents!.path);
    addTearDown(() {
      PathProviderPlatform.instance = originalPlatform;
    });

    // Startup uses the real asset, decoder, controller and empty-state repository.
    // Real file I/O must complete outside the widget test's fake async clock.
    await tester.runAsync(() async {
      await tester.pumpWidget(const MyApp());
      for (var attempt = 0; attempt < 200; attempt++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await tester.pump();
        if (find.byType(StudyShell).evaluate().isNotEmpty) break;
      }
    });
    await tester.pumpAndSettle();

    expect(find.text('无法读取学习数据'), findsNothing);
    expect(find.text('驾考学习'), findsOneWidget);
    expect(find.text('原创训练题 · 非官方'), findsOneWidget);
    expect(find.text('科目一'), findsOneWidget);
    expect(find.text('科目四'), findsOneWidget);
    expect(find.text('2000 题'), findsNWidgets(2));

    await tester.tap(find.byType(NavigationDestination).at(1));
    await tester.pumpAndSettle();
    expect(find.text('错题复习'), findsOneWidget);
    expect(find.text('当前没有待复习的错题'), findsOneWidget);

    await tester.tap(find.byType(NavigationDestination).at(2));
    await tester.pumpAndSettle();
    expect(find.text('还没有自建题本'), findsOneWidget);

    await tester.tap(find.byType(NavigationDestination).first);
    await tester.pumpAndSettle();
    expect(find.text('选择科目'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

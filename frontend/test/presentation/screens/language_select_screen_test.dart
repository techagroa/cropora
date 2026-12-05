import 'package:cropora/presentation/screens/language_select_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('language cards do not overflow on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(140, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: LanguageSelectScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

import 'package:bci_management_system/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app launches with dashboard title', (WidgetTester tester) async {
    await tester.pumpWidget(const BciManagementApp());
    await tester.pumpAndSettle();

    expect(find.text('BCI Management Dashboard'), findsOneWidget);
  });

  testWidgets('add new student workflow works', (WidgetTester tester) async {
    await tester.pumpWidget(const BciManagementApp());
    await tester.pumpAndSettle();

    // Open the Students tab.
    await tester.tap(find.text('Students'));
    await tester.pumpAndSettle();

    // Tap the add student button.
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add Student'));
    await tester.pumpAndSettle();

    // Fill in the student form.
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Student ID'), 'BCI-2026-999');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'), 'Test Student');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'), 'test.student@bci.lk');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Programme'), 'BSc Testing');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Intake'), 'August 2026');

    // Save the student.
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Print all ListTile titles in the current tree.
    final List<String?> tileTitles =
        tester.widgetList(find.byType(ListTile)).map((Widget widget) {
      final ListTile tile = widget as ListTile;
      final Text? titleText = tile.title as Text?;
      return titleText?.data;
    }).toList();
    // ignore: avoid_print
    print('DEBUG: list tile titles = $tileTitles');

    expect(find.byKey(const Key('studentName-BCI-2026-999')), findsOneWidget);
    expect(find.text('Test Student'), findsOneWidget);
    expect(find.text('BCI-2026-999'), findsOneWidget);
  });
}

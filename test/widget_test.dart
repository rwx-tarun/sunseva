import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solarcrm/app.dart';
import 'package:solarcrm/core/translation.dart';
import 'package:solarcrm/data/defaults.dart';
import 'package:solarcrm/data/demo_repository.dart';
import 'package:solarcrm/data/models.dart';
import 'package:solarcrm/state/app_state.dart';

class _FakeTranslation extends Translation {
  @override
  Future<String> translate(String text, String to) async => '[$to] $text';
}

Future<void> _open(
  WidgetTester tester, {
  String lang = 'en',
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  SharedPreferences.setMockInitialValues({'lang': lang});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    SolarApp(repo: DemoRepository(), prefs: prefs, version: '1.0.0'),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('customer raises a complaint', (tester) async {
    await _open(tester);
    await _tap(tester, find.text('Try as customer'));
    expect(find.text('Is your solar working well?'), findsOneWidget);

    await _tap(tester, find.text('Raise a complaint'));
    await _tap(tester, find.text('Battery problem'));
    expect(find.text('Next'), findsNothing);
    await _tap(tester, find.text('Submit complaint'));
    expect(find.text('Write at least a few words'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Battery drains quickly');
    await _tap(tester, find.text('Submit complaint'));
    expect(find.text('SOL-1031'), findsOneWidget);

    await _tap(tester, find.text('View complaint'));
    expect(find.text('Battery drains quickly'), findsOneWidget);
    expect(find.text('Preferred visit'), findsNothing);
    expect(find.text('Internal notes'), findsNothing);
    expect(find.text('Update status'), findsNothing);
  });

  testWidgets('admin rejects with a reason', (tester) async {
    await _open(tester);
    await _tap(tester, find.text('Try as admin'));
    expect(find.text('Needs attention'), findsOneWidget);

    await _tap(tester, find.text('Wiring issue'));
    await _tap(tester, find.text('Update status'));
    await _tap(tester, find.text('Rejected'));
    final save = find.widgetWithText(FilledButton, 'Update status').last;
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await _tap(tester, find.text('Out of warranty'));
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Status updated'), findsOneWidget);
    expect(find.text('Out of warranty'), findsOneWidget);
  });

  testWidgets('language switches without a restart', (tester) async {
    await _open(tester);
    await _tap(tester, find.text('हिन्दी'));
    expect(find.text('ग्राहक के रूप में देखें'), findsOneWidget);
  });

  // Overflow fails a test on its own, so walking the screens is the check.
  for (final lang in ['en', 'hi']) {
    testWidgets('large text fits in $lang', (tester) async {
      await _open(tester, lang: lang, textScale: 1.5);
      await _tap(tester, find.byType(FilledButton));
      await _tap(tester, find.byType(FilledButton));
      await _tap(tester, find.byIcon(Icons.battery_alert_outlined));
      await tester.enterText(find.byType(TextField), 'Some problem here');
      await _tap(tester, find.byType(FilledButton));
      await _tap(tester, find.byType(FilledButton));
      expect(find.text('SOL-1031'), findsOneWidget);
    });

    testWidgets('admin large text fits in $lang', (tester) async {
      await _open(tester, lang: lang, textScale: 1.5);
      await _tap(tester, find.byType(FilledButton).at(1));
      await _tap(tester, find.byIcon(Icons.list_alt_outlined));
      await _tap(tester, find.textContaining('SOL-1029'));
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -900));
      await tester.pumpAndSettle();
      await _tap(tester, find.byType(FilledButton).last);
    });
  }

  testWidgets('translate shows only for the other language', (tester) async {
    Translation.instance = _FakeTranslation();
    addTearDown(() => Translation.instance = Translation());
    await _open(tester);
    await _tap(tester, find.text('Try as admin'));
    await _tap(tester, find.text('Low or no power'));
    expect(find.text('See in English'), findsNothing);
    await _tap(tester, find.byType(BackButton));

    await _tap(tester, find.text('Wiring issue'));
    await _tap(tester, find.text('See in English'));
    const original = 'छत पर वायर से चिंगारी निकल रही है।';
    expect(find.text(original), findsOneWidget);
    expect(find.text('[en] $original'), findsOneWidget);
    await _tap(tester, find.text('Hide translation'));
    expect(find.text('[en] $original'), findsNothing);
  });

  test('version comparison', () {
    expect(AppState.isOlder('1.0.0', '1.1.0'), isTrue);
    expect(AppState.isOlder('1.10.0', '1.9.0'), isFalse);
    expect(AppState.isOlder('1.0.0', ''), isFalse);
  });

  test('missing Hindi falls back to English', () {
    expect(LocalText.from({'en': 'Fan', 'hi': ''}).of('hi'), 'Fan');
    expect(LocalText.from('Plain').of('hi'), 'Plain');
  });

  test('reopening respects the configured window', () {
    final now = DateTime(2026, 1, 10);
    final c = Complaint(
      id: 'a',
      number: 1,
      uid: 'u',
      customer: const Profile(),
      category: '',
      priority: '',
      slot: '',
      visitDate: now,
      description: '',
      status: Status.resolved,
      createdAt: now,
      updatedAt: now,
      resolvedAt: DateTime(2026, 1, 4),
      timeline: const [],
    );
    expect(c.reopenableAt(now, defaultConfig), isTrue);
    expect(
      c.reopenableAt(now.add(const Duration(days: 3)), defaultConfig),
      isFalse,
    );
  });
}

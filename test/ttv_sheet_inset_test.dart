// The Input TTV sheet is drawn edge to edge over the Android system
// navigation bar. Before the inset fix, "Simpan Data TTV" sat underneath the
// 3-button bar and could not be tapped. These tests pin the layout against a
// simulated navigation-bar inset so the regression cannot come back.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/widgets/ttv_sheet.dart';
import 'package:provider/provider.dart';

/// Height of the 3-button navigation bar on the test device, in logical pixels.
const double _navBarHeight = 47;

Future<void> _pumpSheet(
  WidgetTester tester, {
  required double bottomInset,
  double screenHeight = 800,
}) async {
  tester.view.devicePixelRatio = 1.0;
  // Wide enough that Flutter's test font (Ahem, far wider than Roboto) does
  // not overflow the fields; the inset math under test is width independent.
  tester.view.physicalSize = Size(900, screenHeight);
  tester.view.padding = FakeViewPadding(
    bottom: bottomInset * tester.view.devicePixelRatio,
  );
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => PatientProvider(),
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => showInputTtvSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('save button sits above the system navigation bar', (tester) async {
    await _pumpSheet(tester, bottomInset: _navBarHeight);

    final save = find.widgetWithText(FilledButton, 'Simpan Data TTV');
    expect(save, findsOneWidget);

    // Scroll the form to the bottom, exactly as a user would before saving.
    await tester.drag(find.byType(SingleChildScrollView).last, const Offset(0, -2000));
    await tester.pumpAndSettle();

    final button = tester.getRect(save);
    final screen = tester.getRect(find.byType(Scaffold).first);

    // The 3-button bar occupies the bottom `_navBarHeight` pixels of the
    // screen. The whole button must end above that line.
    expect(
      button.bottom,
      lessThanOrEqualTo(screen.bottom - _navBarHeight),
      reason: 'save button must clear the Android navigation bar '
          '(button bottom ${button.bottom}, bar top ${screen.bottom - _navBarHeight})',
    );
  });

  testWidgets('save button still clears the bar while the keyboard is open', (tester) async {
    await _pumpSheet(tester, bottomInset: _navBarHeight);

    // A keyboard of 300 logical pixels is up while the user types.
    tester.view.viewInsets = FakeViewPadding(
      bottom: 300 * tester.view.devicePixelRatio,
    );
    await tester.pumpAndSettle();

    final save = find.widgetWithText(FilledButton, 'Simpan Data TTV');
    await tester.drag(find.byType(SingleChildScrollView).last, const Offset(0, -2000));
    await tester.pumpAndSettle();

    final button = tester.getRect(save);
    final screen = tester.getRect(find.byType(Scaffold).first);

    expect(
      button.bottom,
      lessThanOrEqualTo(screen.bottom - 300 - _navBarHeight),
      reason: 'save button must clear both the keyboard and the navigation bar',
    );
  });
}

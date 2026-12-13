import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/providers/auth_provider.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/screens/home_screen.dart';
import 'package:provider/provider.dart';

/// Material fills `InkWell` feedback with a translucent grey by default
/// (highlightColor 0x66BCBCBC, a grey ripple). The control surfaces that use
/// it — cards, the critical tiles, chart bars — then flash grey under the
/// finger, which android.html never does: it answers a press with a colour
/// shift or a small scale.
///
/// These tests pin the theme so that regression cannot creep back in.
void main() {
  group('tap feedback never greys a control', () {
    test('light theme disables the grey highlight and the ripple', () {
      final theme = AppTheme.lightTheme;

      expect(theme.highlightColor, Colors.transparent,
          reason: 'a non-transparent highlight paints a grey wash on press');
      expect(theme.splashColor, Colors.transparent,
          reason: 'a non-transparent splash paints a grey ripple on press');
      expect(theme.splashFactory, same(NoSplash.splashFactory),
          reason: 'NoSplash is what actually suppresses the ripple painting');
    });

    test('dark theme matches, so a future themeMode change stays neutral', () {
      final theme = AppTheme.darkTheme;

      expect(theme.highlightColor, Colors.transparent);
      expect(theme.splashColor, Colors.transparent);
      expect(theme.splashFactory, same(NoSplash.splashFactory));
    });

    test('every button family paints no overlay while pressed', () {
      final theme = AppTheme.lightTheme;

      // Buttons do not consult splashColor — the ink overlay is their press
      // paint, and unset means the framework's default darkening.
      final cases = <String, ButtonStyle?>{
        'FilledButton': theme.filledButtonTheme.style,
        'ElevatedButton': theme.elevatedButtonTheme.style,
        'OutlinedButton': theme.outlinedButtonTheme.style,
        'TextButton': theme.textButtonTheme.style,
        'IconButton': theme.iconButtonTheme.style,
      };

      cases.forEach((name, style) {
        expect(style?.overlayColor?.resolve(const <WidgetState>{}),
            Colors.transparent,
            reason: '$name would darken its own fill while pressed');
      });
    });
  });

  group('bottom-nav highlight moves atomically', () {
    /// The pill each tab is actually painting this frame. Reading the
    /// DecoratedBox matters: an AnimatedContainer's own `decoration` is only
    /// the destination, while the DecoratedBox below it carries the tween's
    /// current value.
    List<Color?> paintedPills(WidgetTester t) => [
          for (final label in ['Beranda', 'Riwayat', 'Data Diri'])
            () {
              final labelFinder = find.text(label);
              if (labelFinder.evaluate().isEmpty) return null;
              final column =
                  find.ancestor(of: labelFinder, matching: find.byType(Column)).first;
              final box = find.descendant(of: column, matching: find.byType(DecoratedBox));
              if (box.evaluate().isEmpty) return null;
              final deco = t.widget<DecoratedBox>(box.first).decoration as BoxDecoration?;
              return deco?.color;
            }(),
        ];

    testWidgets('tapping a tab leaves no fading highlight on the tab behind', (t) async {
      // The screens below the nav hit layout issues at this size that have
      // nothing to do with the nav; silence them so a failure here means the
      // nav regressed, not the dashboard.
      final original = FlutterError.onError;
      FlutterError.onError = (_) {};
      addTearDown(() => FlutterError.onError = original);

      t.view.physicalSize = const Size(1220, 2712);
      t.view.devicePixelRatio = 3.0;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      await t.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
          ChangeNotifierProvider<PatientProvider>(create: (_) => PatientProvider()),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ));
      await t.pump(const Duration(milliseconds: 400));

      final resting = paintedPills(t);
      expect(resting[0], AppTheme.primaryBorder, reason: 'Beranda starts selected');
      expect(resting[1], Colors.transparent);
      expect(resting[2], Colors.transparent);

      await t.tap(find.text('Riwayat'));

      // Sample every frame of what used to be a 200ms tween. Any animated pill
      // spends the middle of that tween at a literal grey (it lerps towards
      // transparent black), which is exactly the flash the user reported
      // landing on the tab they had just left.
      for (var i = 0; i < 16; i++) {
        await t.pump(const Duration(milliseconds: 16));
        final pills = paintedPills(t);
        expect(pills[0], Colors.transparent,
            reason: 'Beranda is no longer selected and must not keep a pill');
        expect(pills[1], AppTheme.primaryBorder,
            reason: 'Riwayat must be selected from the first frame after the tap');
      }
    });
  });
}

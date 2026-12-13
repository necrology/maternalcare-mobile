import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maternalcare/constants/app_theme.dart';

/// Material fills `InkWell` feedback with a translucent grey by default
/// (highlightColor 0x66BCBCBC, a grey ripple). The control surfaces that use
/// it — cards, the critical tiles, the bottom-nav tabs, chart bars — then flash
/// grey under the finger, which android.html never does: it answers a press
/// with a colour shift or a small scale.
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
}

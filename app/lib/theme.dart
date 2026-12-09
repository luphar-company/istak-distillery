import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

/// Palette — warm bone paper, ink, copper. Matches the website.
class C {
  static const bg = Color(0xFFF2F0EB);
  static const paper = Color(0xFFF8F7F3);
  static const card = Color(0xFFFFFFFF);
  static const tile = Color(0xFFE8E5DE);
  static const ink = Color(0xFF111111);
  static const ink2 = Color(0xFF3B3A37);
  static const muted = Color(0xFF8A8780);
  static const hair = Color(0x1F111111);
  static const copper = Color(0xFFA8683A);
  static const copperLight = Color(0xFFE0A577);
  static const night = Color(0xFF0B0B0C);
}

/// Type — Oswald (display, uppercase) and Jost (text), the website's fonts.
class T {
  static const display = 'Oswald';
  static const text = 'Jost';

  static List<FontVariation> w(double v) => [FontVariation.weight(v)];

  static final hero = TextStyle(
      fontFamily: display, fontSize: 52, height: 0.98, letterSpacing: 0.2, fontVariations: w(500), color: C.ink);
  static final h1 = TextStyle(
      fontFamily: display, fontSize: 34, height: 1.02, letterSpacing: 0.3, fontVariations: w(500), color: C.ink);
  static final h2 = TextStyle(
      fontFamily: display, fontSize: 24, height: 1.08, letterSpacing: 0.4, fontVariations: w(500), color: C.ink);
  static final h3 = TextStyle(
      fontFamily: text, fontSize: 17, height: 1.25, letterSpacing: 0, fontVariations: w(500), color: C.ink);
  static final body = TextStyle(
      fontFamily: text, fontSize: 16, height: 1.55, letterSpacing: 0.05, fontVariations: w(400), color: C.ink2);
  static final small = TextStyle(
      fontFamily: text, fontSize: 13.5, height: 1.4, letterSpacing: 0.1, fontVariations: w(400), color: C.muted);
  static final eyebrow = TextStyle(
      fontFamily: text, fontSize: 11, height: 1.2, letterSpacing: 2.2, fontVariations: w(500), color: C.copper);
  static final label = TextStyle(
      fontFamily: text, fontSize: 13, height: 1.2, letterSpacing: 1.8, fontVariations: w(500), color: C.ink);
  static final price = TextStyle(
      fontFamily: text, fontSize: 16, height: 1.2, letterSpacing: 0.2, fontVariations: w(400), color: C.ink);
}

String amd(int v) {
  final s = v.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '$b ֏';
}

void tap() => HapticFeedback.selectionClick();
void thud() => HapticFeedback.mediumImpact();

final appTheme = CupertinoThemeData(
  brightness: Brightness.light,
  primaryColor: C.ink,
  scaffoldBackgroundColor: C.bg,
  barBackgroundColor: const Color(0xE6F2F0EB),
  textTheme: CupertinoTextThemeData(
    primaryColor: C.ink,
    textStyle: TextStyle(fontFamily: T.text, fontSize: 16, color: C.ink, fontVariations: T.w(400)),
    navTitleTextStyle: TextStyle(fontFamily: T.display, fontSize: 17, letterSpacing: 1.2, color: C.ink, fontVariations: T.w(500)),
    navActionTextStyle: TextStyle(fontFamily: T.text, fontSize: 16, color: C.ink, fontVariations: T.w(400)),
    navLargeTitleTextStyle: TextStyle(fontFamily: T.display, fontSize: 36, color: C.ink, fontVariations: T.w(500)),
  ),
);

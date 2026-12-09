import 'dart:ui' show Size;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:istak/main.dart';
import 'package:istak/state/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('shop tab renders', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    SharedPreferences.setMockInitialValues({'age_ok': true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(IstakApp(store: Store(prefs)));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 7));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Shop').last);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('BOTANICAL GIN'), findsWidgets);
    await tester.pump(const Duration(seconds: 3));
    debugDefaultTargetPlatformOverride = null;
  });
}

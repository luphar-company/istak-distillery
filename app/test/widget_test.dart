import 'package:flutter_test/flutter_test.dart';
import 'package:istak/main.dart';
import 'package:istak/state/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('shows the age gate on first launch', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(IstakApp(store: Store(prefs)));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 7));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('ENTER'), findsOneWidget);
  });
}

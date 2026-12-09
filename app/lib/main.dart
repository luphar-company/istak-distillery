import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/age_gate.dart';
import 'screens/intro.dart';
import 'screens/shell.dart';
import 'state/store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();
  runApp(IstakApp(store: Store(prefs)));
}

class IstakApp extends StatelessWidget {
  const IstakApp({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: store,
      child: CupertinoApp(
        title: 'Istak',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: const _Root(),
      ),
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  bool _introDone = false;

  @override
  Widget build(BuildContext context) {
    final ok = StoreScope.of(context).ageOk;
    final Widget child = !_introDone
        ? Intro(key: const ValueKey('intro'), onDone: () => setState(() => _introDone = true))
        : ok
            ? const Shell(key: ValueKey('shell'))
            : const AgeGate(key: ValueKey('gate'));
    return ColoredBox(
      color: C.night,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 900),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: ScaleTransition(scale: Tween(begin: 1.04, end: 1.0).animate(a), child: child),
        ),
        child: child,
      ),
    );
  }
}

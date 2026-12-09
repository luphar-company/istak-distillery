import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../state/store.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Legal drinking age in Armenia.
const legalAge = 18;

class AgeGate extends StatefulWidget {
  const AgeGate({super.key});

  @override
  State<AgeGate> createState() => _AgeGateState();
}

class _AgeGateState extends State<AgeGate> {
  late DateTime _dob = DateTime(DateTime.now().year - 25, 1, 1);
  bool _touched = false;
  bool _denied = false;

  bool get _oldEnough {
    final now = DateTime.now();
    var age = now.year - _dob.year;
    if (now.month < _dob.month || (now.month == _dob.month && now.day < _dob.day)) age--;
    return age >= legalAge;
  }

  void _continue() {
    if (_oldEnough) {
      thud();
      StoreScope.read(context).confirmAge();
    } else {
      HapticFeedback.heavyImpact();
      setState(() => _denied = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: CupertinoPageScaffold(
        backgroundColor: C.night,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/photos/p-gin-row.webp', fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, .35, .62, 1],
                  colors: [Color(0x990B0B0C), Color(0x660B0B0C), Color(0xF20B0B0C), C.night],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 28),
                    Reveal(child: Image.asset('assets/logo.png', height: 46)),
                    const Spacer(),
                    Reveal(
                      delay: const Duration(milliseconds: 150),
                      child: Column(
                        children: [
                          Text('WELCOME TO ISTAK', style: T.eyebrow.copyWith(color: C.copperLight)),
                          const SizedBox(height: 10),
                          Text('PLEASE CONFIRM\nYOUR AGE',
                              textAlign: TextAlign.center, style: T.hero.copyWith(color: CupertinoColors.white, fontSize: 40)),
                          const SizedBox(height: 12),
                          Text('You must be $legalAge or older to explore and order Istak spirits.',
                              textAlign: TextAlign.center, style: T.body.copyWith(color: const Color(0xB3FFFFFF), fontSize: 15)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    Reveal(
                      delay: const Duration(milliseconds: 300),
                      child: Container(
                        height: 190,
                        decoration: BoxDecoration(
                          color: const Color(0x14FFFFFF),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0x1AFFFFFF), width: 0.5),
                        ),
                        child: CupertinoTheme(
                          data: const CupertinoThemeData(
                            brightness: Brightness.dark,
                            textTheme: CupertinoTextThemeData(
                              dateTimePickerTextStyle: TextStyle(color: CupertinoColors.white, fontSize: 21, letterSpacing: -0.4),
                            ),
                          ),
                          child: CupertinoDatePicker(
                            mode: CupertinoDatePickerMode.date,
                            initialDateTime: _dob,
                            minimumDate: DateTime(now.year - 110),
                            maximumDate: now,
                            dateOrder: DatePickerDateOrder.dmy,
                            onDateTimeChanged: (d) => setState(() {
                              _dob = d;
                              _touched = true;
                              _denied = false;
                            }),
                          ),
                        ),
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      child: _denied
                          ? Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: Text('Sorry — you need to be $legalAge or older to enter.',
                                  textAlign: TextAlign.center, style: T.small.copyWith(color: const Color(0xFFFF8A80), fontSize: 14)),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                    const SizedBox(height: 18),
                    Reveal(
                      delay: const Duration(milliseconds: 420),
                      child: PrimaryButton(label: 'Enter', dark: false, onPressed: _touched ? _continue : null),
                    ),
                    const SizedBox(height: 16),
                    Text('By entering you agree to enjoy our spirits responsibly.',
                        textAlign: TextAlign.center, style: T.small.copyWith(color: const Color(0x73FFFFFF), fontSize: 12)),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

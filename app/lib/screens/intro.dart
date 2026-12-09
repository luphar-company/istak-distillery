import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../theme.dart';

/// Opening screen: the logo is unveiled by a soft light sweep while every
/// bottle and photo is decoded in the background. No progress indicator —
/// it simply hands over once the images are ready (and the reveal has played).
class Intro extends StatefulWidget {
  const Intro({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<Intro> createState() => _IntroState();
}

class _IntroState extends State<Intro> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..forward();
  bool _ready = false;
  bool _played = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        _played = true;
        _maybeLeave();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _preload());
  }

  Future<void> _preload() async {
    final paths = <String>{
      'assets/logo.png',
      for (final p in Catalog.products) p.image,
      for (final f in Catalog.families) f.photo,
      for (final c in Catalog.cocktails) c.image,
      'assets/photos/p-gin-row.webp',
      'assets/photos/p-barrels.webp',
      'assets/photos/p-bar-interior.webp',
    };
    try {
      await Future.wait([for (final p in paths) precacheImage(AssetImage(p), context)])
          .timeout(const Duration(seconds: 6));
    } catch (_) {
      // Whatever has not decoded yet will load in place.
    }
    _ready = true;
    _maybeLeave();
  }

  void _maybeLeave() {
    if (_ready && _played && !_left && mounted) {
      _left = true;
      widget.onDone();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: C.night,
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, _) {
              final t = _c.value;
              final reveal = Curves.easeInOutCubic.transform((t / 0.7).clamp(0.0, 1.0));
              final rule = Curves.easeOutCubic.transform(((t - 0.35) / 0.5).clamp(0.0, 1.0));
              final caption = Curves.easeOut.transform(((t - 0.55) / 0.4).clamp(0.0, 1.0));
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.scale(
                    scale: 1.06 - 0.06 * reveal,
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (r) => LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: const [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                        stops: [0, (reveal * 1.4 - 0.3).clamp(0.0, 1.0), (reveal * 1.4).clamp(0.0, 1.0)],
                      ).createShader(r),
                      child: Image.asset('assets/logo.png', width: 210),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Container(width: 120 * rule, height: 0.6, color: const Color(0x80E0A577)),
                  const SizedBox(height: 16),
                  Opacity(
                    opacity: caption,
                    child: Transform.translate(
                      offset: Offset(0, 6 * (1 - caption)),
                      child: Text('YEREVAN · SINCE 2015',
                          style: T.small.copyWith(color: const Color(0x99FFFFFF), fontSize: 11, letterSpacing: 3, fontWeight: FontWeight.w500)),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

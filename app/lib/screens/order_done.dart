import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../state/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'orders.dart';
import 'shell.dart';

class OrderDoneScreen extends StatefulWidget {
  const OrderDoneScreen({super.key, required this.order});
  final Order order;

  @override
  State<OrderDoneScreen> createState() => _OrderDoneScreenState();
}

class _OrderDoneScreenState extends State<OrderDoneScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 550), HapticFeedback.heavyImpact);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    return CupertinoPageScaffold(
      backgroundColor: C.bg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(flex: 3),
              AnimatedBuilder(
                animation: _c,
                builder: (_, _) => CustomPaint(size: const Size(96, 96), painter: _Check(_c.value)),
              ),
              const SizedBox(height: 28),
              Reveal(
                delay: const Duration(milliseconds: 350),
                child: Column(
                  children: [
                    Text('THANK YOU.', style: T.hero),
                    const SizedBox(height: 10),
                    Text('Order ${o.number} has been received.', style: T.body.copyWith(color: C.ink)),
                    const SizedBox(height: 6),
                    Text(
                      'We will call you at ${o.phone} shortly to confirm your order and ${o.fulfilment == 'Delivery' ? 'delivery time' : 'pickup time'}.',
                      textAlign: TextAlign.center,
                      style: T.body.copyWith(color: C.muted, fontSize: 15),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Reveal(
                delay: const Duration(milliseconds: 500),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(border: Border.all(color: C.hair), borderRadius: BorderRadius.circular(4)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(o.fulfilment.toUpperCase(), style: T.eyebrow.copyWith(color: C.muted)),
                            const SizedBox(height: 2),
                            Text('${o.itemCount} ${o.itemCount == 1 ? 'BOTTLE' : 'BOTTLES'}', style: T.h2.copyWith(fontSize: 18)),
                          ],
                        ),
                      ),
                      Text(amd(o.total), style: T.h2.copyWith(fontSize: 18)),
                    ],
                  ),
                ),
              ),
              const Spacer(flex: 4),
              PrimaryButton(label: 'Continue exploring', onPressed: () => Shell.go(context, 0)),
              const SizedBox(height: 6),
              CupertinoButton(
                onPressed: () {
                  final nav = Navigator.of(context);
                  nav.pushReplacement(CupertinoPageRoute(builder: (_) => OrderDetailScreen(order: o, closeToRoot: true)));
                },
                child: Text('VIEW ORDER', style: T.label.copyWith(color: C.copper, fontSize: 12)),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}

class _Check extends CustomPainter {
  _Check(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final circle = Curves.easeOutCubic.transform((t / 0.55).clamp(0.0, 1.0));
    final tick = Curves.easeOutCubic.transform(((t - 0.45) / 0.55).clamp(0.0, 1.0));

    final ring = Paint()
      ..color = C.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: c, radius: r - 2), -math.pi / 2, math.pi * 2 * circle, false, ring);

    final fill = Paint()..color = C.ink.withValues(alpha: tick);
    canvas.drawCircle(c, (r - 2) * (0.6 + 0.4 * tick), fill);

    final path = Path()
      ..moveTo(size.width * 0.3, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.65)
      ..lineTo(size.width * 0.71, size.height * 0.37);
    final metric = path.computeMetrics().first;
    final drawn = metric.extractPath(0, metric.length * tick);
    canvas.drawPath(
      drawn,
      Paint()
        ..color = CupertinoColors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Check old) => old.t != t;
}

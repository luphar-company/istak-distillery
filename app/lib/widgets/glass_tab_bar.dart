import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';

import '../theme.dart';

class GlassTab {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badge;
  const GlassTab(this.icon, this.activeIcon, this.label, {this.badge = 0});
}

/// Floating tab bar.
/// iOS: a Liquid Glass capsule — blurred, saturated backdrop, specular rim and
/// a sliding lens behind the active tab.
/// Android: a floating pill where the active tab expands to show its label.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({super.key, required this.tabs, required this.index, required this.onTap});
  final List<GlassTab> tabs;
  final int index;
  final ValueChanged<int> onTap;

  static const height = 64.0;

  /// Space content should leave at the bottom for the floating bar.
  static double inset(BuildContext context) => height + _gap(context) + 8;

  static double _gap(BuildContext context) {
    final b = MediaQuery.viewPaddingOf(context).bottom;
    return b > 0 ? b - 12 : 14;
  }

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(_ios ? 22 : 28, 0, _ios ? 22 : 28, _gap(context)),
      child: _ios ? _glass() : _pill(),
    );
  }

  // ---------------------------------------------------------------- iOS glass
  Widget _glass() {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height / 2),
        boxShadow: const [
          BoxShadow(color: Color(0x1F000000), blurRadius: 30, offset: Offset(0, 12)),
          BoxShadow(color: Color(0x0F000000), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: BackdropFilter(
          filter: ImageFilter.compose(
            outer: const ColorFilter.matrix(_saturate),
            inner: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          ),
          child: CustomPaint(
            foregroundPainter: _Rim(),
            child: Container(
              height: height,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xA6FFFFFF), Color(0x7AFFFFFF)],
                ),
              ),
              padding: const EdgeInsets.all(5),
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = c.maxWidth / tabs.length;
                  return Stack(
                    children: [
                      // Sliding lens.
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 520),
                        curve: const ElasticOutCurve(0.9),
                        left: w * index,
                        top: 0,
                        bottom: 0,
                        width: w,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(height / 2),
                            color: const Color(0x14000000),
                            border: Border.all(color: const Color(0x33FFFFFF), width: 0.8),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < tabs.length; i++)
                            Expanded(child: _GlassItem(tab: tabs[i], active: i == index, onTap: () => onTap(i))),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const _saturate = <double>[
    1.6, -0.45, -0.15, 0, 0, //
    -0.2, 1.35, -0.15, 0, 0, //
    -0.2, -0.45, 1.65, 0, 0, //
    0, 0, 0, 1, 0,
  ];

  // ----------------------------------------------------------- Android pill
  Widget _pill() {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xF7FFFFFF),
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(color: const Color(0x0F000000)),
        boxShadow: const [
          BoxShadow(color: Color(0x24000000), blurRadius: 28, offset: Offset(0, 10)),
          BoxShadow(color: Color(0x0D000000), blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            AnimatedFlexible(
              flex: i == index ? 2 : 1,
              child: _PillItem(tab: tabs[i], active: i == index, onTap: () => onTap(i)),
            ),
        ],
      ),
    );
  }
}

/// Specular rim: bright along the top edge, fading round the sides.
class _Rim extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height / 2)).deflate(0.5);
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xF2FFFFFF), Color(0x33FFFFFF), Color(0x14FFFFFF), Color(0x80FFFFFF)],
          stops: [0, .35, .7, 1],
        ).createShader(Offset.zero & size),
    );
    // Soft inner highlight across the top half.
    canvas.drawRRect(
      r.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_Rim old) => false;
}

class _GlassItem extends StatefulWidget {
  const _GlassItem({required this.tab, required this.active, required this.onTap});
  final GlassTab tab;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_GlassItem> createState() => _GlassItemState();
}

class _GlassItemState extends State<_GlassItem> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.active ? C.ink : const Color(0xFF3A3A3C);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 1.12 : 1,
        duration: Duration(milliseconds: _down ? 120 : 380),
        curve: _down ? Curves.easeOut : Curves.elasticOut,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Badged(
              count: widget.tab.badge,
              child: Icon(widget.active ? widget.tab.activeIcon : widget.tab.icon, size: 23, color: color),
            ),
            const SizedBox(height: 2),
            Text(widget.tab.label,
                style: TextStyle(fontSize: 10.5, fontWeight: widget.active ? FontWeight.w600 : FontWeight.w500, color: color, letterSpacing: -0.1)),
          ],
        ),
      ),
    );
  }
}

class _PillItem extends StatelessWidget {
  const _PillItem({required this.tab, required this.active, required this.onTap});
  final GlassTab tab;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: active ? C.ink : const Color(0x00000000),
          borderRadius: BorderRadius.circular(GlassTabBar.height / 2),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Badged(
              count: tab.badge,
              child: Icon(active ? tab.activeIcon : tab.icon, size: 22, color: active ? CupertinoColors.white : const Color(0xFF5E5E63)),
            ),
            Flexible(child: AnimatedSize(
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutCubic,
              child: active
                  ? Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(tab.label,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.fade,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: CupertinoColors.white, letterSpacing: -0.1)),
                    )
                  : const SizedBox.shrink(),
            )),
          ],
        ),
      ),
    );
  }
}

/// Expanded whose flex animates (implemented with a tween on a fractional width).
class AnimatedFlexible extends StatelessWidget {
  const AnimatedFlexible({super.key, required this.flex, required this.child});
  final int flex;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: flex.toDouble()),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Expanded(flex: (v * 100).round(), child: c!),
      child: child,
    );
  }
}

class _Badged extends StatelessWidget {
  const _Badged({required this.count, required this.child});
  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          right: -9,
          top: -5,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (c, a) => ScaleTransition(scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack), child: c),
            child: count == 0
                ? const SizedBox.shrink()
                : Container(
                    key: ValueKey(count),
                    constraints: const BoxConstraints(minWidth: 17),
                    height: 17,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: C.copper,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: CupertinoColors.white, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: Text('$count', style: const TextStyle(color: CupertinoColors.white, fontSize: 10, fontWeight: FontWeight.w700, height: 1)),
                  ),
          ),
        ),
      ],
    );
  }
}

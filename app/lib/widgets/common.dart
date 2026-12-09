import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../data/catalog.dart';
import '../screens/product.dart';
import '../theme.dart';

/// Scales down slightly while pressed.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, required this.onTap, this.scale = 0.97});
  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapCancel: () => _set(false),
      onTapUp: (_) => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: Duration(milliseconds: _down ? 90 : 260),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Solid (or outlined) rectangular button with an uppercase tracked label.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.dark = true,
    this.outline = false,
    this.trailing,
    this.height = 56,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final bool dark;
  final bool outline;
  final String? trailing;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fg = outline ? (dark ? C.ink : CupertinoColors.white) : (dark ? CupertinoColors.white : C.ink);
    final bg = outline ? const Color(0x00000000) : (dark ? C.ink : CupertinoColors.white);
    final enabled = onPressed != null && !busy;
    return Pressable(
      onTap: enabled ? onPressed : null,
      scale: 0.985,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: onPressed == null ? 0.35 : 1,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(4),
            border: outline ? Border.all(color: fg.withValues(alpha: 0.5), width: 1) : null,
          ),
          child: busy
              ? Center(child: CupertinoActivityIndicator(color: fg))
              : Row(
                  children: [
                    Expanded(
                      child: Text(label.toUpperCase(),
                          textAlign: trailing == null ? TextAlign.center : TextAlign.start,
                          style: T.label.copyWith(color: fg, fontSize: 13.5)),
                    ),
                    if (trailing != null) Text(trailing!, style: T.price.copyWith(color: fg.withValues(alpha: 0.75), fontSize: 15)),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Small text link with an arrow, e.g. "DISCOVER →".
class ArrowLink extends StatelessWidget {
  const ArrowLink(this.text, {super.key, this.color = C.ink, this.onTap});
  final String text;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text.toUpperCase(), style: T.label.copyWith(color: color, fontSize: 12)),
        const SizedBox(width: 8),
        Container(width: 22, height: 1, color: color),
      ],
    );
    return onTap == null ? row : GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: row);
  }
}

/// Product tile: bottle on its tinted stage, name and price set below on paper.
class BottleCard extends StatelessWidget {
  const BottleCard({super.key, required this.product, this.heroTag = '', this.width, this.index});
  final Product product;
  final String heroTag;
  final double? width;
  final int? index;

  @override
  Widget build(BuildContext context) {
    final p = product;
    return Pressable(
      onTap: () => ProductScreen.open(context, p, heroTag: heroTag),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(0, -0.2),
                            radius: 0.95,
                            colors: p.darkStage
                                ? const [Color(0xFF34404A), C.night]
                                : [Color.lerp(p.tint, CupertinoColors.white, 0.5)!, p.tint],
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Hero(
                        tag: 'bottle-${p.id}$heroTag',
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 20, 12, 14),
                          child: Image.asset(p.image, fit: BoxFit.contain),
                        ),
                      ),
                    ),
                    if (index != null)
                      Positioned(
                        left: 12,
                        top: 12,
                        child: Text(index!.toString().padLeft(2, '0'),
                            style: T.small.copyWith(fontSize: 11, letterSpacing: 1.2, color: p.darkStage ? const Color(0x99FFFFFF) : C.muted)),
                      ),
                    if (p.limited) const Positioned(right: 10, top: 10, child: Tag('Limited', dark: true)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(p.family.short.toUpperCase(), style: T.eyebrow.copyWith(fontSize: 10, color: p.darkStage ? C.copper : p.accent)),
            const SizedBox(height: 5),
            Text(p.name.toUpperCase(),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: T.h2.copyWith(fontSize: 17, letterSpacing: 0.6)),
            const SizedBox(height: 3),
            Text(p.sizes.length > 1 ? 'from ${amd(p.fromPrice)}' : amd(p.fromPrice), style: T.small.copyWith(color: C.ink2)),
          ],
        ),
      ),
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.dark = false});
  final String text;
  final bool dark;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: dark ? const Color(0x26FFFFFF) : const Color(0x00000000),
          border: Border.all(color: dark ? const Color(0x4DFFFFFF) : C.copper.withValues(alpha: 0.6), width: 0.8),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Text(text.toUpperCase(),
            style: T.eyebrow.copyWith(fontSize: 9.5, letterSpacing: 1.6, color: dark ? CupertinoColors.white : C.copper)),
      );
}

/// Section heading: "01 — EYEBROW" over an Oswald title.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.eyebrow, this.subtitle, this.action, this.onAction, this.dark = false});
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final String? action;
  final VoidCallback? onAction;
  final bool dark;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (eyebrow != null) ...[
                    Text(eyebrow!.toUpperCase(), style: T.eyebrow),
                    const SizedBox(height: 10),
                  ],
                  Text(title.toUpperCase(), style: T.h1.copyWith(fontSize: 30, color: dark ? CupertinoColors.white : C.ink)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 8),
                    Text(subtitle!, style: T.small.copyWith(fontSize: 14, color: dark ? const Color(0xB3FFFFFF) : C.muted)),
                  ],
                ],
              ),
            ),
            if (action != null) ...[
              const SizedBox(width: 12),
              Padding(padding: const EdgeInsets.only(bottom: 4), child: ArrowLink(action!, onTap: onAction)),
            ],
          ],
        ),
      );
}

/// A list with fine hairline rules — no cards.
class Group extends StatelessWidget {
  const Group({super.key, required this.children, this.header, this.footer});
  final List<Widget> children;
  final String? header;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      items.add(children[i]);
      items.add(Container(height: 0.6, color: C.hair));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null) ...[
            Text(header!.toUpperCase(), style: T.eyebrow.copyWith(color: C.muted)),
            const SizedBox(height: 6),
          ],
          Container(height: 0.6, color: C.hair),
          ...items,
          if (footer != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(footer!, style: T.small),
            ),
        ],
      ),
    );
  }
}

class Row2 extends StatelessWidget {
  const Row2(this.label, this.value, {super.key, this.onTap, this.icon, this.strong = false});
  final String label;
  final String value;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: C.copper),
            const SizedBox(width: 12),
          ],
          Text(label,
              style: strong
                  ? T.h2.copyWith(fontSize: 18, letterSpacing: 0.8)
                  : T.body.copyWith(color: C.ink, fontSize: 15)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.right,
                style: strong ? T.h2.copyWith(fontSize: 18) : T.body.copyWith(color: C.muted, fontSize: 15)),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 8),
            const Icon(CupertinoIcons.arrow_up_right, size: 14, color: C.muted),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: row);
  }
}

/// Text tabs with a sliding copper underline.
class UnderlineTabs<V> extends StatelessWidget {
  const UnderlineTabs({super.key, required this.items, required this.value, required this.onChanged, this.dark = false});
  final Map<V, String> items;
  final V value;
  final ValueChanged<V> onChanged;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final keys = items.keys.toList();
    final index = keys.indexOf(value);
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth / keys.length;
      return SizedBox(
        height: 44,
        child: Stack(
          children: [
            Positioned(left: 0, right: 0, bottom: 0, child: Container(height: 0.6, color: dark ? const Color(0x33FFFFFF) : C.hair)),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              left: w * index + w * 0.2,
              width: w * 0.6,
              bottom: 0,
              height: 1.6,
              child: const ColoredBox(color: C.copper),
            ),
            Row(
              children: [
                for (final k in keys)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (k == value) return;
                        tap();
                        onChanged(k);
                      },
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 250),
                          style: T.label.copyWith(
                            fontSize: 12.5,
                            color: k == value
                                ? (dark ? CupertinoColors.white : C.ink)
                                : (dark ? const Color(0x80FFFFFF) : C.muted),
                          ),
                          child: Text(items[k]!.toUpperCase()),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

/// Square checkbox with a short label.
class CheckRow extends StatelessWidget {
  const CheckRow({super.key, required this.value, required this.onChanged, required this.child});
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        tap();
        onChanged(!value);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                color: value ? C.ink : const Color(0x00000000),
                border: Border.all(color: value ? C.ink : C.muted, width: 1.2),
                borderRadius: BorderRadius.circular(3),
              ),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 160),
                opacity: value ? 1 : 0,
                child: const Icon(CupertinoIcons.checkmark_alt, size: 16, color: CupertinoColors.white),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

/// Collapsing editorial page header: eyebrow + big Oswald title that folds into
/// a compact blurred bar with a centred title.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.eyebrow, this.leading, this.trailing});
  final String title;
  final String? eyebrow;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SliverPersistentHeader(
      pinned: true,
      delegate: _PageHeaderDelegate(title: title, eyebrow: eyebrow, top: top, leading: leading, trailing: trailing),
    );
  }
}

class _PageHeaderDelegate extends SliverPersistentHeaderDelegate {
  _PageHeaderDelegate({required this.title, required this.top, this.eyebrow, this.leading, this.trailing});
  final String title;
  final String? eyebrow;
  final double top;
  final Widget? leading;
  final Widget? trailing;

  @override
  double get minExtent => top + 48;
  @override
  double get maxExtent => top + 140;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final t = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    return SizedBox(
      height: (maxExtent - shrinkOffset).clamp(minExtent, maxExtent),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24 * t, sigmaY: 24 * t),
          child: Container(
            decoration: BoxDecoration(
              color: Color.lerp(C.bg, const Color(0xE6F2F0EB), t),
              border: Border(bottom: BorderSide(color: C.hair.withValues(alpha: C.hair.a * t), width: 0.6)),
            ),
            child: Stack(
              children: [
                // Large title.
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 16,
                  child: Opacity(
                    opacity: (1 - t * 1.6).clamp(0.0, 1.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (eyebrow != null) ...[
                          Text(eyebrow!.toUpperCase(), style: T.eyebrow),
                          const SizedBox(height: 10),
                        ],
                        Text(title.toUpperCase(), style: T.hero.copyWith(fontSize: 44)),
                      ],
                    ),
                  ),
                ),
                // Compact bar.
                Positioned(
                  top: top,
                  left: 0,
                  right: 0,
                  height: 48,
                  child: Row(
                    children: [
                      SizedBox(width: 64, child: leading),
                      Expanded(
                        child: Opacity(
                          opacity: ((t - 0.5) * 2).clamp(0.0, 1.0),
                          child: Text(title.toUpperCase(),
                              textAlign: TextAlign.center, style: T.h2.copyWith(fontSize: 16, letterSpacing: 1.6)),
                        ),
                      ),
                      SizedBox(width: 64, child: trailing == null ? null : Center(child: trailing)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_PageHeaderDelegate old) =>
      old.title != title || old.top != top || old.trailing != trailing || old.leading != leading;
}

/// Fades and lifts its child in once, after an optional delay.
class Reveal extends StatefulWidget {
  const Reveal({super.key, required this.child, this.delay = Duration.zero, this.offset = 24});
  final Widget child;
  final Duration delay;
  final double offset;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final Animation<double> _a = CurvedAnimation(parent: _c, curve: const Cubic(0.16, 1, 0.3, 1));
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        builder: (_, child) => Opacity(
          opacity: _a.value,
          child: Transform.translate(offset: Offset(0, widget.offset * (1 - _a.value)), child: child),
        ),
        child: widget.child,
      );
}

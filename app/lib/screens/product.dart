import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../state/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.product, required this.heroTag});
  final Product product;
  final String heroTag;

  static void open(BuildContext context, Product p, {String heroTag = ''}) {
    tap();
    Navigator.of(context, rootNavigator: true).push(
      CupertinoPageRoute(builder: (_) => ProductScreen(product: p, heroTag: heroTag)),
    );
  }

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> with SingleTickerProviderStateMixin {
  late Volume _size = widget.product.sizes.length > 1 ? widget.product.sizes[1] : widget.product.sizes.first;
  int _qty = 1;
  bool _added = false;
  final _scroll = ScrollController();
  late final _float = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();

  @override
  void dispose() {
    _scroll.dispose();
    _float.dispose();
    super.dispose();
  }

  void _add() {
    thud();
    StoreScope.read(context).add(widget.product, _size, _qty);
    setState(() => _added = true);
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _added = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final mq = MediaQuery.of(context);
    final dark = p.darkStage;
    final related = Catalog.inFamily(p.familyId).where((x) => x.id != p.id).toList();
    final stageH = mq.size.height * 0.6;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: CupertinoPageScaffold(
      child: Stack(
        children: [
          CustomScrollView(
            controller: _scroll,
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(
                child: SizedBox(
                  height: stageH,
                  child: ClipRect(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: const Alignment(0, -0.15),
                              radius: 0.95,
                              colors: dark
                                  ? const [Color(0xFF34404A), C.night]
                                  : [Color.lerp(p.tint, CupertinoColors.white, 0.55)!, p.tint],
                            ),
                          ),
                        ),
                        // Large faint family word behind the bottle.
                        Positioned(
                          top: mq.padding.top + 70,
                          left: 0,
                          right: 0,
                          child: Text(
                            p.family.short.toUpperCase(),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: 'CupertinoSystemDisplay',
                              fontSize: 112,
                              height: 1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -4,
                              color: (dark ? CupertinoColors.white : p.accent).withValues(alpha: dark ? 0.06 : 0.1),
                            ),
                          ),
                        ),
                        AnimatedBuilder(
                          animation: Listenable.merge([_scroll, _float]),
                          builder: (_, child) {
                            final s = _scroll.hasClients ? _scroll.offset : 0.0;
                            final prog = (s / stageH).clamp(0.0, 1.0);
                            final t = _float.value * 2 * math.pi;
                            return Transform.translate(
                              offset: Offset(0, s * 0.35 + math.sin(t) * 6),
                              child: Transform.scale(scale: (1 - prog * 0.25) * (s < 0 ? 1 - s / 900 : 1), child: child),
                            );
                          },
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(28, mq.padding.top + 52, 28, 30),
                            child: Hero(
                              tag: 'bottle-${p.id}${widget.heroTag}',
                              child: Image.asset(p.image, fit: BoxFit.contain),
                            ),
                          ),
                        ),
                        // Floor shadow.
                        Positioned(
                          bottom: 26,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              width: 140,
                              height: 14,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(70),
                                boxShadow: [BoxShadow(color: Color(dark ? 0x66000000 : 0x2E000000), blurRadius: 24, spreadRadius: 2)],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 30, 24, 0),
                  child: Reveal(
                    offset: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('${p.family.name.toUpperCase()} · ${p.abv}%', style: T.eyebrow.copyWith(color: p.darkStage ? C.copper : p.accent)),
                            if (p.limited) ...[const SizedBox(width: 10), const Tag('Limited')],
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(p.name.toUpperCase(), style: T.hero.copyWith(fontSize: 40)),
                        const SizedBox(height: 10),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          transitionBuilder: (c, a) => FadeTransition(opacity: a, child: c),
                          child: Text(amd(_size.price), key: ValueKey(_size.label), style: T.price.copyWith(fontSize: 20, color: C.ink2)),
                        ),
                        const SizedBox(height: 26),
                        Text(p.text, style: T.body),
                        const SizedBox(height: 32),
                        Text('VOLUME', style: T.eyebrow.copyWith(color: C.muted)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (final s in p.sizes) ...[
                              Expanded(
                                child: _SizeBox(
                                  size: s,
                                  selected: s.label == _size.label,
                                  onTap: () {
                                    tap();
                                    setState(() => _size = s);
                                  },
                                ),
                              ),
                              if (s != p.sizes.last) const SizedBox(width: 10),
                            ],
                            for (var i = p.sizes.length; i < 3; i++) ...[const SizedBox(width: 10), const Expanded(child: SizedBox())],
                          ],
                        ),
                        const SizedBox(height: 26),
                        Row(
                          children: [
                            Text('QUANTITY', style: T.eyebrow.copyWith(color: C.muted)),
                            const Spacer(),
                            Stepper(value: _qty, onChanged: (v) => setState(() => _qty = v)),
                          ],
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Group(
                  header: 'Details',
                  children: [
                    Row2('Strength', '${p.abv}% ABV'),
                    Row2('Volumes', p.sizes.map((s) => s.label).join(' · ')),
                    Row2('Family', p.family.name),
                    Row2('Character', p.family.medium),
                    const Row2('Made in', 'Yerevan, Armenia'),
                  ],
                ),
              ),
              if (related.isNotEmpty) ...[
                const SliverToBoxAdapter(child: SizedBox(height: 52)),
                const SliverToBoxAdapter(child: SectionHeader('Same family', eyebrow: 'You may also like')),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 310,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: related.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 14),
                      itemBuilder: (_, i) => BottleCard(product: related[i], width: 170, heroTag: '-r${p.id}'),
                    ),
                  ),
                ),
              ],
              SliverToBoxAdapter(child: SizedBox(height: 130 + mq.padding.bottom)),
            ],
          ),
          // Compact bar that fades in once the stage has scrolled away.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _scroll,
              builder: (_, _) {
                final s = _scroll.hasClients ? _scroll.offset : 0.0;
                final t = ((s - (stageH - mq.padding.top - 110)) / 60).clamp(0.0, 1.0);
                if (t == 0) return const SizedBox.shrink();
                return IgnorePointer(
                  child: Opacity(
                    opacity: t,
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                        child: Container(
                          height: mq.padding.top + 56,
                          padding: EdgeInsets.only(top: mq.padding.top),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: dark ? const Color(0xE60B0B0C) : const Color(0xE6F2F0EB),
                            border: Border(bottom: BorderSide(color: dark ? const Color(0x22FFFFFF) : C.hair, width: 0.6)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 70),
                            child: Text(p.name.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: T.h2.copyWith(fontSize: 16, letterSpacing: 1.2, color: dark ? CupertinoColors.white : C.ink)),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // Floating back and bag buttons.
          Positioned(
            top: mq.padding.top + 6,
            left: 14,
            right: 14,
            child: Row(
              children: [
                _RoundButton(icon: CupertinoIcons.chevron_back, dark: dark, onTap: () => Navigator.of(context).pop()),
                const Spacer(),
                _RoundButton(icon: CupertinoIcons.bag, dark: dark, onTap: () => Shell.go(context, 2)),
              ],
            ),
          ),
          // Sticky add-to-bag bar.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, mq.padding.bottom > 0 ? mq.padding.bottom : 12),
                  decoration: const BoxDecoration(
                    color: Color(0xD9F2F0EB),
                    border: Border(top: BorderSide(color: C.hair, width: 0.6)),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    child: _added
                        ? Container(
                            key: const ValueKey('added'),
                            height: 56,
                            decoration: BoxDecoration(color: C.copper, borderRadius: BorderRadius.circular(4)),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(CupertinoIcons.checkmark_alt, color: CupertinoColors.white, size: 18),
                                const SizedBox(width: 10),
                                Text('ADDED TO BAG', style: T.label.copyWith(color: CupertinoColors.white, fontSize: 13.5)),
                              ],
                            ),
                          )
                        : PrimaryButton(
                            key: const ValueKey('add'),
                            label: 'Add to Bag',
                            trailing: amd(_size.price * _qty),
                            onPressed: _add,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap, this.dark = false});
  final IconData icon;
  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.9,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            width: 40,
            height: 40,
            color: dark ? const Color(0x33FFFFFF) : const Color(0xB3FFFFFF),
            alignment: Alignment.center,
            child: Icon(icon, size: 20, color: dark ? CupertinoColors.white : C.ink),
          ),
        ),
      ),
    );
  }
}

class Stepper extends StatelessWidget {
  const Stepper({super.key, required this.value, required this.onChanged, this.min = 1, this.compact = false});
  final int value;
  final int min;
  final bool compact;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final h = compact ? 32.0 : 40.0;
    Widget btn(IconData i, bool enabled, int to) => CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: Size(h, h),
          onPressed: enabled
              ? () {
                  tap();
                  onChanged(to);
                }
              : null,
          child: Icon(i, size: compact ? 14 : 16, color: enabled ? C.ink : const Color(0xFFC4C1BA)),
        );
    return Container(
      height: h,
      decoration: BoxDecoration(border: Border.all(color: C.hair, width: 1), borderRadius: BorderRadius.circular(4)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(CupertinoIcons.minus, value > min, value - 1),
          SizedBox(
            width: compact ? 22 : 30,
            child: Text('$value', textAlign: TextAlign.center, style: T.price.copyWith(fontSize: compact ? 15 : 16)),
          ),
          btn(CupertinoIcons.plus, value < 24, value + 1),
        ],
      ),
    );
  }
}

class _SizeBox extends StatelessWidget {
  const _SizeBox({required this.size, required this.selected, required this.onTap});
  final Volume size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 62,
        decoration: BoxDecoration(
          color: selected ? C.ink : const Color(0x00000000),
          border: Border.all(color: selected ? C.ink : C.hair, width: 1),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(size.label.toUpperCase(),
                style: T.h2.copyWith(fontSize: 16, letterSpacing: 0.8, color: selected ? CupertinoColors.white : C.ink)),
            const SizedBox(height: 2),
            Text(amd(size.price), style: T.small.copyWith(fontSize: 11.5, color: selected ? const Color(0xB3FFFFFF) : C.muted)),
          ],
        ),
      ),
    );
  }
}

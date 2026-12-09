import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'cocktail.dart';
import 'product.dart';
import 'shell.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _scroll = ScrollController();
  final _offset = ValueNotifier<double>(0);
  bool _overHero = true;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    _offset.value = _scroll.offset;
    final mq = MediaQuery.of(context);
    final over = _scroll.offset < _heroHeight(mq) - mq.padding.top - 44;
    if (over != _overHero) setState(() => _overHero = over);
  }

  static double _heroHeight(MediaQueryData mq) => mq.size.height * 0.86;

  @override
  void dispose() {
    _scroll.dispose();
    _offset.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final heroH = _heroHeight(mq);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overHero ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: CupertinoPageScaffold(
        child: Stack(
          children: [
            CustomScrollView(
              controller: _scroll,
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                SliverToBoxAdapter(
                  child: ValueListenableBuilder<double>(
                    valueListenable: _offset,
                    builder: (_, o, _) => _Hero(height: heroH, offset: o),
                  ),
                ),
                const SliverToBoxAdapter(child: _Collection()),
                const SliverToBoxAdapter(child: SizedBox(height: 48)),
                const SliverToBoxAdapter(child: _Edition()),
                const SliverToBoxAdapter(child: SizedBox(height: 56)),
                const SliverToBoxAdapter(
                  child: SectionHeader('Three families', eyebrow: '03 — The spirits', subtitle: 'One distillery, three ways with grain and fruit'),
                ),
                for (final f in Catalog.families)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                      child: _FamilyCard(f),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 42)),
                const SliverToBoxAdapter(child: SectionHeader('Five serves', eyebrow: '04 — At the bar', subtitle: 'Recipes from the Istak bar')),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 300,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: Catalog.cocktails.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => _CocktailCard(Catalog.cocktails[i]),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 48)),
                const SliverToBoxAdapter(child: _Process()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 48, 20, 24 + mq.padding.bottom),
                    child: Column(
                      children: [
                        Image.asset('assets/logo.png', height: 30, color: const Color(0x33000000)),
                        const SizedBox(height: 12),
                        Text('Crafted in Yerevan · Please enjoy responsibly.', style: T.small, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Compact blurred bar once the hero has scrolled away.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                ignoring: _overHero,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 240),
                  opacity: _overHero ? 0 : 1,
                  child: ClipRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                      child: Container(
                        height: mq.padding.top + 44,
                        padding: EdgeInsets.only(top: mq.padding.top),
                        decoration: const BoxDecoration(
                          color: Color(0xD9F2F0EB),
                          border: Border(bottom: BorderSide(color: C.hair, width: 0.5)),
                        ),
                        alignment: Alignment.center,
                        child: GestureDetector(
                          onTap: () => _scroll.animateTo(0, duration: const Duration(milliseconds: 700), curve: Curves.easeOutCubic),
                          child: Image.asset('assets/logo.png', height: 24, color: C.ink),
                        ),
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

// ---------------------------------------------------------------------- Hero

class _Hero extends StatelessWidget {
  const _Hero({required this.height, required this.offset});
  final double height;
  final double offset;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final pull = offset < 0 ? -offset : 0.0; // overscroll stretch
    final scrolled = offset > 0 ? offset : 0.0;
    final progress = (scrolled / height).clamp(0.0, 1.0);

    // The hero is a fixed-height box. Everything is clipped to it, so the photo
    // never slides over the content below; overscroll grows it upward instead.
    return SizedBox(
      height: height,
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        maxHeight: height + pull,
        child: SizedBox(
          height: height + pull,
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Parallax: the photo moves at 40% of scroll speed and eases in scale.
                Transform.translate(
                  offset: Offset(0, scrolled * 0.4),
                  child: Transform.scale(
                    scale: 1.08 - 0.08 * progress + pull / height * 0.6,
                    child: Image.asset('assets/photos/p-gin-arch.webp', fit: BoxFit.cover),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0, .25, .5, .78, 1],
                      colors: [Color(0x99000000), Color(0x1A000000), Color(0x33000000), Color(0xB3000000), Color(0xF20B0B0C)],
                    ),
                  ),
                ),
                // Darkens as you scroll away.
                IgnorePointer(child: ColoredBox(color: Color.fromRGBO(11, 11, 12, progress * 0.7))),
                Positioned(
                  top: top + 12,
                  left: 0,
                  right: 0,
                  child: Opacity(
                    opacity: (1 - progress * 3).clamp(0.0, 1.0),
                    child: Center(child: Reveal(child: Image.asset('assets/logo.png', height: 38))),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 40,
                  child: Transform.translate(
                    offset: Offset(0, -scrolled * 0.25),
                    child: Opacity(
                      opacity: (1 - progress * 2.2).clamp(0.0, 1.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Reveal(
                            delay: const Duration(milliseconds: 150),
                            child: Text('ISTAK DISTILLERY · YEREVAN',
                                style: T.eyebrow.copyWith(color: const Color(0xFFE0A577), letterSpacing: 1.6)),
                          ),
                          const SizedBox(height: 12),
                          Reveal(
                            delay: const Duration(milliseconds: 260),
                            offset: 40,
                            child: Text('WHERE HARMONY', style: T.hero.copyWith(color: CupertinoColors.white, fontSize: 54)),
                          ),
                          Reveal(
                            delay: const Duration(milliseconds: 360),
                            offset: 40,
                            child: Text('BEGINS.', style: T.hero.copyWith(color: CupertinoColors.white, fontSize: 54)),
                          ),
                          const SizedBox(height: 14),
                          Reveal(
                            delay: const Duration(milliseconds: 480),
                            child: Text('Gin, vodka and apple brandy, distilled in copper from Armenian grain and fruit.',
                                style: T.body.copyWith(color: const Color(0xD9FFFFFF), fontSize: 15.5)),
                          ),
                          const SizedBox(height: 26),
                          Reveal(
                            delay: const Duration(milliseconds: 600),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Pressable(
                                    onTap: () => Shell.go(context, 1),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                                      decoration: BoxDecoration(color: CupertinoColors.white, borderRadius: BorderRadius.circular(4)),
                                      child: Text('SHOP THE COLLECTION',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: T.label.copyWith(fontSize: 12.5)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                const _ScrollCue(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScrollCue extends StatefulWidget {
  const _ScrollCue();
  @override
  State<_ScrollCue> createState() => _ScrollCueState();
}

class _ScrollCueState extends State<_ScrollCue> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0x66FFFFFF))),
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final t = Curves.easeInOut.transform(_c.value);
          return Opacity(
            opacity: math.sin(_c.value * math.pi),
            child: Transform.translate(
              offset: Offset(0, -6 + 12 * t),
              child: const Icon(CupertinoIcons.arrow_down, color: CupertinoColors.white, size: 18),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- Collection

/// Full-width bottle carousel: bottles scale and turn in 3D as they move,
/// and the section's colour shifts to match the bottle in front.
class _Collection extends StatefulWidget {
  const _Collection();
  @override
  State<_Collection> createState() => _CollectionState();
}

class _CollectionState extends State<_Collection> {
  static final _items = Catalog.products.where((p) => !p.limited).toList();
  final _pc = PageController(viewportFraction: 0.5);
  int _index = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  double get _page => _pc.hasClients && _pc.position.haveDimensions ? _pc.page ?? 0 : 0;

  Color _bg(double page) {
    final i = page.floor().clamp(0, _items.length - 1);
    final j = (i + 1).clamp(0, _items.length - 1);
    return Color.lerp(_items[i].tint, _items[j].tint, page - page.floor())!;
  }

  @override
  Widget build(BuildContext context) {
    final p = _items[_index];
    return AnimatedBuilder(
      animation: _pc,
      builder: (context, child) => ColoredBox(color: _bg(_page), child: child),
      child: Padding(
        padding: const EdgeInsets.only(top: 44, bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('01 — THE COLLECTION', style: T.eyebrow),
                        const SizedBox(height: 10),
                        Text('SWIPE THROUGH\nTHE CELLAR', style: T.h1),
                      ],
                    ),
                  ),
                  Text('${(_index + 1).toString().padLeft(2, '0')} / ${_items.length.toString().padLeft(2, '0')}',
                      style: T.small.copyWith(color: C.ink2, fontFeatures: const [FontFeature.tabularFigures()])),
                ],
              ),
            ),
            SizedBox(
              height: 400,
              child: PageView.builder(
                controller: _pc,
                itemCount: _items.length,
                onPageChanged: (i) {
                  tap();
                  setState(() => _index = i);
                },
                itemBuilder: (context, i) => AnimatedBuilder(
                  animation: _pc,
                  builder: (context, child) {
                    final d = (_page - i).clamp(-1.5, 1.5);
                    final a = d.abs().clamp(0.0, 1.0);
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0012)
                        ..translateByDouble(0.0, 34 * a, 0.0, 1.0)
                        ..rotateY(d * 0.3)
                        ..scaleByDouble(1 - 0.3 * a, 1 - 0.3 * a, 1.0, 1.0),
                      child: Opacity(opacity: 1 - 0.35 * a, child: child),
                    );
                  },
                  child: GestureDetector(
                    onTap: () => ProductScreen.open(context, _items[i], heroTag: '-c'),
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        // Soft floor shadow.
                        Positioned(
                          bottom: 18,
                          child: Container(
                            width: 120,
                            height: 18,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(60),
                              boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 22, spreadRadius: 2)],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 20, 0, 24),
                          child: Hero(tag: 'bottle-${_items[i].id}-c', child: Image.asset(_items[i].image, fit: BoxFit.contain)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(a), child: c),
                ),
                layoutBuilder: (cur, prev) => Stack(alignment: Alignment.topLeft, children: [...prev, ?cur]),
                child: Row(
                  key: ValueKey(p.id),
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${p.family.short.toUpperCase()} · ${p.abv}%', style: T.eyebrow.copyWith(color: p.accent)),
                          const SizedBox(height: 4),
                          Text(p.name.toUpperCase(), style: T.h1.copyWith(fontSize: 30)),
                          const SizedBox(height: 4),
                          Text(p.sizes.length > 1 ? 'From ${amd(p.fromPrice)}' : amd(p.fromPrice), style: T.body.copyWith(color: C.ink2)),
                        ],
                      ),
                    ),
                    Pressable(
                      onTap: () => ProductScreen.open(context, p, heroTag: '-c'),
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: const BoxDecoration(color: C.ink, shape: BoxShape.circle),
                        child: const Icon(CupertinoIcons.arrow_right, color: CupertinoColors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < _items.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _index ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _index ? C.ink : const Color(0x33000000),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- Edition

class _Edition extends StatefulWidget {
  const _Edition();
  @override
  State<_Edition> createState() => _EditionState();
}

class _EditionState extends State<_Edition> with SingleTickerProviderStateMixin {
  late final _float = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const p = Catalog.edition;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Pressable(
        onTap: () => ProductScreen.open(context, p, heroTag: '-e'),
        child: Container(
          height: 460,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            gradient: const RadialGradient(center: Alignment(0.45, 0.1), radius: 1.0, colors: [Color(0xFF34404A), C.night]),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                right: -70,
                top: 70,
                bottom: 0,
                width: 300,
                child: AnimatedBuilder(
                  animation: _float,
                  builder: (_, child) {
                    final t = _float.value * 2 * math.pi;
                    return Transform.translate(
                      offset: Offset(0, math.sin(t) * 8),
                      child: Transform.rotate(angle: math.sin(t + 1) * 0.025, child: child),
                    );
                  },
                  child: Hero(tag: 'bottle-${p.id}-e', child: Image.asset(p.image, fit: BoxFit.contain)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('02 — LIMITED EDITION', style: T.eyebrow.copyWith(color: const Color(0xFF9CC3DA))),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: 200,
                      child: Text('202 ×\nTIGRAN\nTSITOGHTSYAN', style: T.h1.copyWith(color: CupertinoColors.white, fontSize: 30)),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: 150,
                      child: Text('A bottle as a canvas, by the Armenian artist.',
                          style: T.small.copyWith(color: const Color(0xB3FFFFFF), fontSize: 14)),
                    ),
                    const Spacer(),
                    Text(amd(p.fromPrice), style: T.price.copyWith(color: CupertinoColors.white, fontSize: 17)),
                    const SizedBox(height: 6),
                    const ArrowLink('Discover', color: Color(0xFF9CC3DA)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- Family cards

class _FamilyCard extends StatelessWidget {
  const _FamilyCard(this.f);
  final Family f;

  @override
  Widget build(BuildContext context) {
    final bottles = Catalog.inFamily(f.id).where((p) => !p.limited).take(3).toList();
    return Pressable(
      onTap: () {
        Shell.shopFilter.value = f.id;
        Shell.go(context, 1);
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 230,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(f.photo, fit: BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xE6000000), Color(0x40000000)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${Catalog.inFamily(f.id).length} SPIRITS',
                              style: T.eyebrow.copyWith(color: const Color(0xFFE0A577), letterSpacing: 1.2)),
                          const SizedBox(height: 6),
                          Text(f.name.toUpperCase(), style: T.h2.copyWith(color: CupertinoColors.white, fontSize: 24)),
                          const SizedBox(height: 6),
                          Text(f.medium, style: T.small.copyWith(color: const Color(0xCCFFFFFF))),
                          const Spacer(),
                          const ArrowLink('Explore', color: CupertinoColors.white),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 120,
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          for (var i = bottles.length - 1; i >= 0; i--)
                            Positioned(
                              bottom: 0,
                              right: i * 26.0,
                              height: 180 - i * 18.0,
                              child: Image.asset(bottles[i].image, fit: BoxFit.contain),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- Process

class _Process extends StatelessWidget {
  const _Process();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 380,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset('assets/photos/p-barrels.webp', fit: BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xD9000000)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('SINCE 2015', style: T.eyebrow.copyWith(color: const Color(0xFFE0A577), letterSpacing: 1.4)),
                    const SizedBox(height: 8),
                    Text('COPPER, OAK\nAND PATIENCE.', style: T.h1.copyWith(color: CupertinoColors.white)),
                    const SizedBox(height: 10),
                    Text(
                      'Natural fermentation, copper distillation, spring water and time in the cellar — every bottle is made in Yerevan.',
                      style: T.body.copyWith(color: const Color(0xD9FFFFFF), fontSize: 15),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Cocktail

class _CocktailCard extends StatelessWidget {
  const _CocktailCard(this.c);
  final Cocktail c;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => CocktailSheet.open(context, c),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          width: 220,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(c.image, fit: BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [.45, 1],
                    colors: [Color(0x00000000), Color(0xB3000000)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(c.name.toUpperCase(), style: T.h2.copyWith(color: CupertinoColors.white, fontSize: 19)),
                    const SizedBox(height: 2),
                    Text(c.note, style: T.small.copyWith(color: const Color(0xCCFFFFFF))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

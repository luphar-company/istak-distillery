import 'package:cupertino_ui/cupertino_ui.dart';

import '../data/catalog.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'product.dart';

class CocktailSheet extends StatelessWidget {
  const CocktailSheet({super.key, required this.c, this.controller});
  final Cocktail c;

  static void open(BuildContext context, Cocktail c) {
    tap();
    showCupertinoSheet(context: context, scrollableBuilder: (_, controller) => CocktailSheet(c: c, controller: controller));
  }

  final ScrollController? controller;

  Product? get _base {
    for (final p in Catalog.products) {
      if (c.base.endsWith(p.name) || c.base == p.name) return p;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final base = _base;
    return CupertinoPageScaffold(
      child: CustomScrollView(
        controller: controller,
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.05,
                  child: Hero(tag: 'cocktail-${c.name}', child: Image.asset(c.image, fit: BoxFit.cover)),
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(34, 34),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(color: Color(0x66000000), shape: BoxShape.circle),
                      child: const Icon(CupertinoIcons.xmark, size: 15, color: CupertinoColors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.note.toUpperCase(), style: T.eyebrow),
                  const SizedBox(height: 6),
                  Text(c.name.toUpperCase(), style: T.h1),
                  const SizedBox(height: 14),
                  Text(c.method, style: T.body),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Group(
              header: 'Ingredients',
              children: [for (final it in c.items) Row2(it[1], it[0])],
            ),
          ),
          if (base != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 40),
                child: Pressable(
                  onTap: () {
                    tap();
                    final nav = Navigator.of(context, rootNavigator: true);
                    nav.pop();
                    nav.push(CupertinoPageRoute(builder: (_) => ProductScreen(product: base, heroTag: '-k')));
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(border: Border.all(color: C.hair), borderRadius: BorderRadius.circular(4)),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(color: base.tint, borderRadius: BorderRadius.circular(3)),
                          padding: const EdgeInsets.all(4),
                          child: Image.asset(base.image),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Made with', style: T.small),
                              const SizedBox(height: 2),
                              Text(base.name.toUpperCase(), style: T.h2.copyWith(fontSize: 18)),
                            ],
                          ),
                        ),
                        const Icon(CupertinoIcons.chevron_forward, size: 16, color: Color(0xFFC4C4C7)),
                        const SizedBox(width: 6),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:cupertino_ui/cupertino_ui.dart';

import '../data/catalog.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'shell.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  static const _filters = {'all': 'All', 'gin': 'Gin', 'vodka': 'Vodka', 'brandy': 'Brandy'};

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return CupertinoPageScaffold(
      child: ValueListenableBuilder<String>(
        valueListenable: Shell.shopFilter,
        builder: (context, filter, _) {
          final items = filter == 'all' ? Catalog.products : Catalog.inFamily(filter);
          final family = filter == 'all' ? null : Catalog.family(filter);
          return CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              const PageHeader(title: 'The Collection', eyebrow: 'Shop · Istak Distillery'),
              SliverPersistentHeader(pinned: true, delegate: _FilterBar(filter)),
              SliverToBoxAdapter(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: Padding(
                    key: ValueKey(filter),
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${items.length.toString().padLeft(2, '0')} ${items.length == 1 ? 'SPIRIT' : 'SPIRITS'}'
                            '${family == null ? '' : ' · ${family.medium.toUpperCase()}'}',
                            style: T.eyebrow.copyWith(color: C.muted, fontSize: 10)),
                        const SizedBox(height: 10),
                        Text(
                          family?.intro ??
                              'Juniper gins, malt vodkas and apple brandy aged in oak — every bottle distilled in copper in Yerevan.',
                          style: T.body.copyWith(fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, bottom + 20),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 28,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.56,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => Reveal(
                      key: ValueKey('$filter-${items[i].id}'),
                      delay: Duration(milliseconds: 50 * i),
                      offset: 22,
                      child: BottleCard(product: items[i], heroTag: '-s', index: i + 1),
                    ),
                    childCount: items.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterBar extends SliverPersistentHeaderDelegate {
  _FilterBar(this.filter);
  final String filter;

  @override
  double get minExtent => 48;
  @override
  double get maxExtent => 48;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      height: maxExtent,
      color: const Color(0xF5F2F0EB),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.bottomCenter,
      child: UnderlineTabs<String>(
        items: ShopScreen._filters,
        value: filter,
        onChanged: (v) => Shell.shopFilter.value = v,
      ),
    );
  }

  @override
  bool shouldRebuild(_FilterBar old) => old.filter != filter;
}

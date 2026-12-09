import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../state/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'checkout.dart';
import 'orders.dart';
import 'product.dart';
import 'shell.dart';

class BagScreen extends StatelessWidget {
  const BagScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final empty = store.lines.isEmpty;

    void openOrders() => Navigator.of(context).push(CupertinoPageRoute(builder: (_) => const OrdersScreen()));

    return CupertinoPageScaffold(
      child: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              PageHeader(
                title: 'Your Bag',
                eyebrow: empty ? 'Bag' : '${store.count} ${store.count == 1 ? 'bottle' : 'bottles'}',
                trailing: store.orders.isEmpty
                    ? null
                    : GestureDetector(
                        onTap: openOrders,
                        child: Text('ORDERS', style: T.label.copyWith(fontSize: 11, color: C.copper)),
                      ),
              ),
              if (empty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(40, 0, 40, bottom),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(width: 28, height: 1, color: C.copper),
                        const SizedBox(height: 22),
                        Text('NOTHING HERE YET', style: T.h2),
                        const SizedBox(height: 10),
                        Text('Gin, vodka and apple brandy, made in Yerevan.',
                            textAlign: TextAlign.center, style: T.body.copyWith(color: C.muted, fontSize: 15)),
                        const SizedBox(height: 28),
                        SizedBox(width: double.infinity, child: PrimaryButton(label: 'Explore the collection', onPressed: () => Shell.go(context, 1))),
                        const SizedBox(height: 36),
                        if (store.orders.isNotEmpty) ArrowLink('Your orders', color: C.copper, onTap: openOrders),
                      ],
                    ),
                  ),
                )
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                  sliver: SliverList.separated(
                    itemCount: store.lines.length,
                    separatorBuilder: (_, _) => Container(height: 0.6, color: C.hair, margin: const EdgeInsets.symmetric(vertical: 18)),
                    itemBuilder: (_, i) => _LineTile(line: store.lines[i]),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
                SliverToBoxAdapter(
                  child: Group(
                    header: 'Summary',
                    footer: 'Choose delivery or pickup at checkout. We call to confirm every order, its delivery time and cost.',
                    children: [
                      Row2('Subtotal', amd(store.subtotal)),
                      const Row2('Delivery', 'Confirmed by phone'),
                      Row2('TOTAL', amd(store.subtotal), strong: true),
                    ],
                  ),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 110 + bottom)),
              ],
            ],
          ),
          if (!empty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: Container(
                    padding: EdgeInsets.fromLTRB(20, 12, 20, bottom),
                    color: const Color(0xD9F2F0EB),
                    child: PrimaryButton(
                      label: 'Checkout',
                      trailing: amd(store.subtotal),
                      onPressed: () => Navigator.of(context, rootNavigator: true)
                          .push(CupertinoPageRoute(builder: (_) => const CheckoutScreen())),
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

class _LineTile extends StatelessWidget {
  const _LineTile({required this.line});
  final BagLine line;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.read(context);
    final p = line.product;
    return Dismissible(
      key: ValueKey(line.key),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        thud();
        store.remove(line);
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 8),
        child: Text('REMOVE', style: T.label.copyWith(fontSize: 11, color: const Color(0xFFB3261E))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => ProductScreen.open(context, p, heroTag: '-b'),
            child: Container(
              width: 92,
              height: 116,
              decoration: BoxDecoration(color: p.darkStage ? C.night : p.tint, borderRadius: BorderRadius.circular(4)),
              padding: const EdgeInsets.all(8),
              child: Hero(tag: 'bottle-${p.id}-b', child: Image.asset(p.image, fit: BoxFit.contain)),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: SizedBox(
              height: 116,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.family.short.toUpperCase(), style: T.eyebrow.copyWith(fontSize: 10, color: p.darkStage ? C.copper : p.accent)),
                  const SizedBox(height: 5),
                  Text(p.name.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: T.h2.copyWith(fontSize: 18)),
                  const SizedBox(height: 3),
                  Text('${line.size.label} · ${p.abv}% ABV', style: T.small),
                  const Spacer(),
                  Row(
                    children: [
                      Stepper(value: line.qty, min: 0, compact: true, onChanged: (v) => store.setQty(line, v)),
                      const Spacer(),
                      Text(amd(line.total), style: T.price),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

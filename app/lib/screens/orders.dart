import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/catalog.dart';
import '../state/store.dart';
import '../theme.dart';
import '../widgets/common.dart';

String _date(DateTime d) {
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return '${d.day} ${m[d.month - 1]} ${d.year}, $hh:$mm';
}

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = StoreScope.of(context).orders;
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          PageHeader(
            title: 'Orders',
            eyebrow: 'Your history',
            leading: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
              child: const Icon(CupertinoIcons.arrow_left, color: C.ink, size: 22),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 40),
            sliver: SliverToBoxAdapter(
              child: Group(
                children: [
                  for (final o in orders)
                    Row2(
                      o.number,
                      '${_date(o.placedAt).split(',').first} · ${amd(o.total)}',
                      onTap: () => Navigator.of(context).push(CupertinoPageRoute(builder: (_) => OrderDetailScreen(order: o))),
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

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.order, this.closeToRoot = false});
  final Order order;
  final bool closeToRoot;

  @override
  Widget build(BuildContext context) {
    final o = order;
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(o.number),
        border: null,
        backgroundColor: const Color(0xE6F2F0EB),
        automaticallyImplyLeading: !closeToRoot,
        trailing: closeToRoot
            ? CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: Text('DONE', style: T.label.copyWith(fontSize: 12, color: C.copper)),
              )
            : null,
      ),
      child: ListView(
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 64, bottom: 40),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFE0A577), shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text('AWAITING CONFIRMATION CALL', style: T.eyebrow.copyWith(color: C.ink2)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(amd(o.total), style: T.hero.copyWith(fontSize: 40)),
                const SizedBox(height: 2),
                Text('Placed ${_date(o.placedAt)}', style: T.small),
              ],
            ),
          ),
          Group(
            header: 'Items',
            children: [
              for (final l in o.lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 36,
                        height: 44,
                        child: Image.asset(
                          Catalog.products.where((p) => p.id == l['id']).map((p) => p.image).firstOrNull ?? 'assets/bottles/b-botanical.webp',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${l['name']}'.toUpperCase(), style: T.h2.copyWith(fontSize: 16)),
                            Text('${l['size']} × ${l['qty']}', style: T.small),
                          ],
                        ),
                      ),
                      Text(amd((l['price'] as int) * (l['qty'] as int)), style: T.body.copyWith(color: C.ink)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 26),
          Group(
            header: o.fulfilment,
            children: [
              Row2('Name', o.name),
              Row2('Phone', o.phone),
              Row2(o.fulfilment == 'Delivery' ? 'Address' : 'Pickup', o.address),
              Row2('Payment', o.payment),
              if (o.note.isNotEmpty) Row2('Note', o.note),
            ],
          ),
          const SizedBox(height: 26),
          Group(
            header: 'Questions about your order?',
            children: [
              Row2('Call', Catalog.phone, icon: CupertinoIcons.phone, onTap: () => launchUrl(Uri.parse('tel:${Catalog.phoneHref}'))),
              Row2('Email', Catalog.email, icon: CupertinoIcons.mail, onTap: () => launchUrl(Uri.parse('mailto:${Catalog.email}?subject=Order ${o.number}'))),
            ],
          ),
        ],
      ),
    );
  }
}

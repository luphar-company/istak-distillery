import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/catalog.dart';
import '../theme.dart';
import '../widgets/common.dart';

class VisitScreen extends StatelessWidget {
  const VisitScreen({super.key});

  int get _today => DateTime.now().weekday; // 1 = Monday

  bool _isToday(String label) => switch (label) {
        'Monday – Thursday' => _today <= 4,
        'Friday' => _today == 5,
        'Saturday' => _today == 6,
        _ => _today == 7,
      };

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          const PageHeader(title: 'Visit Istak', eyebrow: 'Republic Square, Yerevan'),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: SizedBox(
                  height: 300,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset('assets/photos/p-bar-interior.webp', fit: BoxFit.cover),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [.4, 1],
                            colors: [Color(0x00000000), Color(0xCC000000)],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('THE BAR & DISTILLERY', style: T.eyebrow.copyWith(color: const Color(0xFFE0A577), letterSpacing: 1.2)),
                            const SizedBox(height: 6),
                            Text('SEE WHERE\nIT IS MADE.', style: T.h1.copyWith(color: CupertinoColors.white, fontSize: 32)),
                            const SizedBox(height: 6),
                            Text('Tastings, cocktails and the copper stills, in the centre of Yerevan.',
                                style: T.small.copyWith(color: const Color(0xD9FFFFFF), fontSize: 14)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Group(
              header: 'Location',
              children: [
                Row2(
                  'Address',
                  Catalog.address,
                  icon: CupertinoIcons.location_solid,
                  onTap: () => launchUrl(
                    Uri.parse('https://maps.apple.com/?q=${Uri.encodeComponent('Istak Distillery, ${Catalog.address}')}'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
          SliverToBoxAdapter(
            child: Group(
              header: 'Opening hours',
              children: [
                for (final h in Catalog.hours)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(h[0],
                              style: T.body.copyWith(color: C.ink, fontWeight: _isToday(h[0]) ? FontWeight.w600 : null)),
                        ),
                        if (_isToday(h[0])) ...[const Tag('Today'), const SizedBox(width: 10)],
                        Text(h[1],
                            style: T.body.copyWith(
                              color: _isToday(h[0]) ? C.ink : C.muted,
                              fontWeight: _isToday(h[0]) ? FontWeight.w600 : null,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            )),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
          SliverToBoxAdapter(
            child: Group(
              header: 'Contact',
              footer: 'For private tastings, events and corporate gifts — Christmas Gin and Bar Edition bottles can be personalised.',
              children: [
                Row2('Call', Catalog.phone, icon: CupertinoIcons.phone_fill, onTap: () => launchUrl(Uri.parse('tel:${Catalog.phoneHref}'))),
                Row2('Email', Catalog.email, icon: CupertinoIcons.mail_solid, onTap: () => launchUrl(Uri.parse('mailto:${Catalog.email}'))),
                Row2('Website', 'istakdistillery.net', icon: CupertinoIcons.globe,
                    onTap: () => launchUrl(Uri.parse('https://istakdistillery.net'), mode: LaunchMode.externalApplication)),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 44, 20, 40 + mq.padding.bottom),
              child: Column(
                children: [
                  Image.asset('assets/logo.png', height: 26, color: const Color(0x33000000)),
                  const SizedBox(height: 12),
                  Text('Not for sale to persons under 18.\nPlease enjoy responsibly.', textAlign: TextAlign.center, style: T.small),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../state/store.dart';
import '../theme.dart';
import '../widgets/glass_tab_bar.dart';
import 'bag.dart';
import 'discover.dart';
import 'shop.dart';
import 'visit.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  static final tabs = CupertinoTabController();

  /// Switch tab and pop that tab back to its first page.
  static void go(BuildContext context, int index) {
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    tabs.index = index;
  }

  /// Shop tab filter ('all' or a family id); Discover sets it for "See all".
  static final shopFilter = ValueNotifier<String>('all');

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final _keys = List.generate(4, (_) => GlobalKey<NavigatorState>());
  final _built = <int>{0};

  @override
  void initState() {
    super.initState();
    Shell.tabs.index = 0;
    Shell.tabs.addListener(_onTab);
  }

  void _onTab() => setState(() => _built.add(Shell.tabs.index));

  @override
  void dispose() {
    Shell.tabs.removeListener(_onTab);
    super.dispose();
  }

  void _select(int i) {
    tap();
    if (i == Shell.tabs.index) {
      // Tapping the current tab returns it to its root page.
      _keys[i].currentState?.popUntil((r) => r.isFirst);
    } else {
      Shell.tabs.index = i;
    }
  }

  Widget _tab(int i) => switch (i) {
        0 => const DiscoverScreen(),
        1 => const ShopScreen(),
        2 => const BagScreen(),
        _ => const VisitScreen(),
      };

  @override
  Widget build(BuildContext context) {
    final count = StoreScope.of(context).count;
    final index = Shell.tabs.index;
    final mq = MediaQuery.of(context);
    // Tab content scrolls underneath the floating bar; give it room at the end.
    final inner = mq.copyWith(padding: mq.padding.copyWith(bottom: GlassTabBar.inset(context)));

    return CupertinoPageScaffold(
      child: Stack(
        children: [
          MediaQuery(
            data: inner,
            child: IndexedStack(
              index: index,
              children: [
                for (var i = 0; i < 4; i++)
                  _built.contains(i)
                      ? AnnotatedRegion<SystemUiOverlayStyle>(
                          // Discover sets its own style over the dark hero; light tabs need dark icons.
                          value: SystemUiOverlayStyle.dark,
                          child: HeroMode(
                            enabled: i == index,
                            child: CupertinoTabView(navigatorKey: _keys[i], builder: (_) => _tab(i)),
                          ),
                        )
                      : const SizedBox.shrink(),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlassTabBar(
              index: index,
              onTap: _select,
              tabs: [
                const GlassTab(CupertinoIcons.sparkles, CupertinoIcons.sparkles, 'Discover'),
                const GlassTab(CupertinoIcons.square_grid_2x2, CupertinoIcons.square_grid_2x2_fill, 'Shop'),
                GlassTab(CupertinoIcons.bag, CupertinoIcons.bag_fill, 'Bag', badge: count),
                const GlassTab(CupertinoIcons.location, CupertinoIcons.location_fill, 'Visit'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'holdings_screen.dart';
import 'market_screen.dart';
import 'orders_screen.dart';
import 'watchlist_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _i = 0;
  // Feed is global, so screens that are rebuilt always read current prices.
  static const _pages = <Widget>[WatchlistScreen(), MarketScreen(), HoldingsScreen(), OrdersScreen()];

  @override
  Widget build(BuildContext context) {
    return Theme(
        data: kAppTheme,
        child: Scaffold(
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: KeyedSubtree(key: ValueKey(_i), child: _pages[_i]),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _i,
            onDestinationSelected: (v) => setState(() => _i = v),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.star_border), selectedIcon: Icon(Icons.star), label: 'Watchlist'),
              NavigationDestination(icon: Icon(Icons.show_chart), label: 'Market'),
              NavigationDestination(icon: Icon(Icons.pie_chart_outline), selectedIcon: Icon(Icons.pie_chart), label: 'Holdings'),
              NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Orders'),
            ],
          ),
        ));
  }
}
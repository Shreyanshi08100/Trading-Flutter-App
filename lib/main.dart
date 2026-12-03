import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/market_feed.dart';
import 'state/portfolio_store.dart';
import 'state/watchlist_store.dart';
import 'ui/app_scope.dart';
import 'ui/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final feed = MarketFeed()..start();
  final watchlists = WatchlistStore(prefs)..load();
  final portfolio = PortfolioStore(prefs)..load();
  runApp(TradingApp(feed: feed, watchlists: watchlists, portfolio: portfolio));
}

class TradingApp extends StatelessWidget {
  const TradingApp({super.key, required this.feed, required this.watchlists, required this.portfolio});
  final MarketFeed feed;
  final WatchlistStore watchlists;
  final PortfolioStore portfolio;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      feed: feed,
      watchlists: watchlists,
      portfolio: portfolio,
      child: MaterialApp(
        title: '021 Trading',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
        darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark, colorSchemeSeed: Colors.indigo),
        home: const HomeShell(),
      ),
    );
  }
}

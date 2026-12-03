import 'package:flutter/material.dart' hide Ink;

import '../core/money.dart';
import '../core/stocks.dart';
import 'app_scope.dart';
import 'app_theme.dart';
import 'live_widgets.dart';
import 'stock_row.dart';
import 'ticket_screen.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final feed = AppScope.of(context).feed;
    return Scaffold(
      appBar: AppBar(
        title: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('Live Market'),
          const SizedBox(width: 10),
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: kUp,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: kUp.withValues(alpha: 0.6), blurRadius: 8)],
            ),
          ),
        ]),
        actions: [
          // Debug setting: tick rate per stock (x10 stocks = total ticks/sec)
          ValueListenableBuilder<int>(
            valueListenable: feed.tickRate,
            builder: (_, rate, __) => PopupMenuButton<int>(
              tooltip: 'Tick rate',
              icon: const Icon(Icons.speed),
              initialValue: rate,
              onSelected: (v) => feed.tickRate.value = v,
              itemBuilder: (_) => [
                for (final r in const [1, 2, 5, 10, 20])
                  PopupMenuItem(value: r, child: Text('$r tick/s per stock (${r * kStocks.length}/s total)')),
              ],
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: kStocks.length + 1,
        itemBuilder: (_, i) {
          if (i == 0) return const Padding(padding: EdgeInsets.only(bottom: 12), child: _MoverCard());
          final sym = kStocks[i - 1].symbol;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: StockRow(key: ValueKey(sym), symbol: sym),
          );
        },
      ),
    );
  }
}

/// Spotlight on the biggest % mover right now (up or down).
class _MoverCard extends StatelessWidget {
  const _MoverCard();

  @override
  Widget build(BuildContext context) {
    final feed = AppScope.of(context).feed;
    final all = Listenable.merge([for (final s in kStocks) feed.quote(s.symbol)]);
    return ListenableBuilder(
      listenable: all,
      builder: (context, _) {
        var best = kStocks.first.symbol;
        for (final s in kStocks) {
          if (feed.quote(s.symbol).value.changeBps.abs() > feed.quote(best).value.changeBps.abs()) best = s.symbol;
        }
        final q = feed.quote(best).value;
        final c = changeColor(context, q.change);
        return Material(
          color: Ink.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: BorderSide(color: Ink.line)),
          child: InkWell(
            onTap: () => openTicket(context, best),
            child: Stack(children: [
              Positioned(left: 0, right: 0, bottom: 0, height: 64, child: LiveSpark(quote: feed.quote(best), fill: true)),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Biggest mover', style: TextStyle(color: Ink.muted, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(best, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -1)),
                      Text(stockOf(best).name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Ink.muted)),
                      const SizedBox(height: 28),
                    ]),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(formatPaise(q.ltp), style: kTab.copyWith(fontSize: 22, fontWeight: FontWeight.w800, color: c)),
                    const SizedBox(height: 6),
                    ChangePill(q: q, showAbs: true),
                  ]),
                ]),
              ),
            ]),
          ),
        );
      },
    );
  }
}
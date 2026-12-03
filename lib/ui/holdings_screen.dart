import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Ink;

import '../core/money.dart';
import '../data/models.dart';
import 'app_scope.dart';
import 'app_theme.dart';
import 'live_widgets.dart';
import 'ticket_screen.dart';

enum HoldingSort { pnl, symbol, value }

class HoldingsScreen extends StatefulWidget {
  const HoldingsScreen({super.key});
  @override
  State<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends State<HoldingsScreen> {
  HoldingSort _sort = HoldingSort.pnl;
  List<String> _order = const [];
  Timer? _resort;

  @override
  void initState() {
    super.initState();
    // Rows update themselves per tick. Only the ORDER is recomputed here, at
    // a calm 2 Hz, and the list is rebuilt only if the order actually changed.
    _resort = Timer.periodic(const Duration(milliseconds: 500), (_) => _recompute());
    WidgetsBinding.instance.addPostFrameCallback((_) => _recompute(force: true));
  }

  @override
  void dispose() {
    _resort?.cancel();
    super.dispose();
  }

  void _recompute({bool force = false}) {
    if (!mounted) return;
    final scope = AppScope.of(context);
    final hs = scope.portfolio.holdings.values.toList();
    int pnl(Holding h) => h.qty * scope.feed.ltp(h.symbol) - h.totalCost;
    int val(Holding h) => h.qty * scope.feed.ltp(h.symbol);
    switch (_sort) {
      case HoldingSort.pnl:
        hs.sort((a, b) => pnl(b).compareTo(pnl(a)));
      case HoldingSort.symbol:
        hs.sort((a, b) => a.symbol.compareTo(b.symbol));
      case HoldingSort.value:
        hs.sort((a, b) => val(b).compareTo(val(a)));
    }
    final next = hs.map((h) => h.symbol).toList();
    if (force || !listEquals(next, _order)) setState(() => _order = next);
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return ListenableBuilder(
      listenable: scope.portfolio,
      builder: (context, _) {
        // Make sure the order reflects buys/sells immediately.
        final syms = scope.portfolio.holdings.keys.toSet();
        final order = [..._order.where(syms.contains), ...syms.where((s) => !_order.contains(s))];
        return Scaffold(
          appBar: AppBar(
            title: const Text('Holdings'),
            actions: [
              PopupMenuButton<HoldingSort>(
                icon: const Icon(Icons.sort),
                tooltip: 'Sort',
                initialValue: _sort,
                onSelected: (s) {
                  _sort = s;
                  _recompute(force: true);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: HoldingSort.pnl, child: Text('P&L (high → low)')),
                  PopupMenuItem(value: HoldingSort.symbol, child: Text('Symbol (A → Z)')),
                  PopupMenuItem(value: HoldingSort.value, child: Text('Current value')),
                ],
              ),
            ],
          ),
          body: order.isEmpty
              ? const EmptyState(
              icon: Icons.pie_chart_outline,
              title: 'No holdings yet',
              subtitle: 'Place a buy order from the Watchlist or Market tab')
              : ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            itemCount: order.length + 1,
            itemBuilder: (_, i) {
              if (i == 0) return Padding(padding: const EdgeInsets.only(bottom: 14), child: _Summary(scope: scope));
              final sym = order[i - 1];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _HoldingRow(key: ValueKey(sym), symbol: sym),
              );
            },
          ),
        );
      },
    );
  }
}

/// Aggregate totals. Rebuilds on ticks of held symbols only; computed from the
/// same quotes as the rows, so it always equals the sum of the rows.
/// The line behind the numbers is the portfolio's value over this session.
class _Summary extends StatefulWidget {
  const _Summary({required this.scope});
  final AppScope scope;

  @override
  State<_Summary> createState() => _SummaryState();
}

class _SummaryState extends State<_Summary> {
  final List<double> _hist = [];

  @override
  Widget build(BuildContext context) {
    final scope = widget.scope;
    final holdings = scope.portfolio.holdings.values.toList();
    final listenable = Listenable.merge([for (final h in holdings) scope.feed.quote(h.symbol)]);
    return ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        var invested = 0, current = 0;
        for (final h in holdings) {
          invested += h.totalCost;
          current += h.qty * scope.feed.ltp(h.symbol);
        }
        final pnl = current - invested;
        final c = changeColor(context, pnl);
        if (_hist.isEmpty || _hist.last != current.toDouble()) {
          _hist.add(current.toDouble());
          if (_hist.length > 80) _hist.removeAt(0);
        }
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Ink.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Ink.line),
          ),
          child: Stack(children: [
            Positioned(left: 0, right: 0, bottom: 0, height: 80, child: SparkLine(values: List.of(_hist), color: c)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Current value', style: TextStyle(color: Ink.muted, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(formatPaise(current), style: kTab.copyWith(fontSize: 38, fontWeight: FontWeight.w800, letterSpacing: -1.5)),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: c.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
                  child: Text('${formatPaise(pnl, showSign: true)} (${formatBps(toBps(pnl, invested))})',
                      style: kTab.copyWith(fontWeight: FontWeight.w800, color: c)),
                ),
                const SizedBox(height: 4),
                Text('Invested ${formatPaise(invested)}', style: kTab.copyWith(fontSize: 12, color: Ink.muted)),
                const SizedBox(height: 56),
              ]),
            ),
          ]),
        );
      },
    );
  }
}

class _HoldingRow extends StatelessWidget {
  const _HoldingRow({super.key, required this.symbol});
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return ListenableBuilder(
      listenable: scope.portfolio,
      builder: (context, _) {
        final h = scope.portfolio.holdings[symbol];
        if (h == null) return const SizedBox.shrink();
        return Material(
          color: Ink.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Ink.line)),
          child: InkWell(
            onTap: () => openTicket(context, symbol),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: FlashBuilder(
                quote: scope.feed.quote(symbol),
                builder: (context, q) {
                  final value = h.qty * q.ltp;
                  final pnl = value - h.totalCost;
                  final c = changeColor(context, pnl);
                  return Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(children: [
                      StockAvatar(symbol),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(symbol, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                          Text('Qty ${h.qty} · Avg ${formatPaise(h.avgCost)}', style: const TextStyle(fontSize: 12, color: Ink.muted)),
                          Text('LTP ${formatPaise(q.ltp)}', style: kTab.copyWith(fontSize: 12, color: Ink.muted)),
                        ]),
                      ),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(formatPaise(value), style: kTab.copyWith(fontSize: 15, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('${formatPaise(pnl, showSign: true)} (${formatBps(toBps(pnl, h.totalCost))})',
                            style: kTab.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: c)),
                      ]),
                    ]),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
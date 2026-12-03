import 'package:flutter/material.dart' hide Ink;

import '../core/money.dart';
import '../data/models.dart';
import 'app_scope.dart';
import 'app_theme.dart';
import 'live_widgets.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AppScope.of(context).portfolio;
    return ListenableBuilder(
      listenable: p,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Orders')),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SurfaceCard(
              child: Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: Ink.accent.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.account_balance_wallet_outlined, color: Ink.accent),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Wallet', style: TextStyle(color: Ink.muted, fontWeight: FontWeight.w600)),
                    Text(formatPaise(p.balance),
                        style: kTab.copyWith(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                  ]),
                ),
              ]),
            ),
          ),
          Expanded(
            child: p.orders.isEmpty
                ? const EmptyState(icon: Icons.receipt_long_outlined, title: 'No orders yet', subtitle: 'Orders you place show up here')
                : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: p.orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final o = p.orders[i];
                final buy = o.side == Side.buy;
                final t = o.time;
                String two(int n) => n.toString().padLeft(2, '0');
                return SurfaceCard(
                  radius: 18,
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: (buy ? kUp : kDown).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                      child: Icon(buy ? Icons.south_west : Icons.north_east, size: 20, color: buy ? kUp : kDown),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${buy ? 'Bought' : 'Sold'} ${o.symbol}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        Text('${o.qty} @ ${formatPaise(o.price)}', style: kTab.copyWith(fontSize: 13)),
                        Text('${t.year}-${two(t.month)}-${two(t.day)} ${two(t.hour)}:${two(t.minute)}:${two(t.second)}',
                            style: kTab.copyWith(fontSize: 11, color: Ink.muted)),
                      ]),
                    ),
                    Text(formatPaise(o.value), style: kTab.copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
                  ]),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
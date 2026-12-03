import 'package:flutter/material.dart' hide Ink;

import '../core/stocks.dart';
import 'app_scope.dart';
import 'app_theme.dart';
import 'live_widgets.dart';
import 'ticket_screen.dart';

/// A single stock card. Bound to the feed BY SYMBOL, so it can be reordered,
/// moved between lists or shown in several lists with always-correct prices.
/// Callers provide the outer margin.
class StockRow extends StatelessWidget {
  const StockRow({super.key, required this.symbol, this.leading, this.trailing});
  final String symbol;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final feed = AppScope.of(context).feed;
    return Material(
      color: Ink.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Ink.line)),
      child: InkWell(
        onTap: () => openTicket(context, symbol),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              if (leading != null) leading!,
              StockAvatar(symbol),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(symbol, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.2)),
                    Text(stockOf(symbol).name,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Ink.muted)),
                  ],
                ),
              ),
              SizedBox(width: 46, height: 30, child: LiveSpark(quote: feed.quote(symbol))),
              const SizedBox(width: 6),
              FlashBuilder(quote: feed.quote(symbol), builder: (_, q) => PriceColumn(q: q)),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
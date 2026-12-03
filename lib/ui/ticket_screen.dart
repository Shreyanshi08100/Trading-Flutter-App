import 'package:flutter/material.dart' hide Ink;
import 'package:flutter/services.dart';

import '../core/money.dart';
import '../core/stocks.dart';
import '../data/models.dart';
import 'app_scope.dart';
import 'app_theme.dart';
import 'live_widgets.dart';

void openTicket(BuildContext context, String symbol, {Side side = Side.buy}) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => Theme(data: kAppTheme, child: TicketScreen(symbol: symbol, side: side))));
}

class TicketScreen extends StatefulWidget {
  const TicketScreen({super.key, required this.symbol, this.side = Side.buy});
  final String symbol;
  final Side side;
  @override
  State<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends State<TicketScreen> {
  late String _symbol = widget.symbol;
  late Side _side = widget.side;
  final _qty = TextEditingController();

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  void _submit() {
    final scope = AppScope.of(context);
    // Price is read at the moment of submission (not from a stale build).
    final ltp = scope.feed.ltp(_symbol);
    try {
      final order = scope.portfolio.placeOrder(_side, _symbol, _qty.text, ltp);
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => Theme(data: kAppTheme, child: ConfirmationScreen(order: order))));
    } on StateError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  void _addQty(int n) => _qty.text = ((parseQuantity(_qty.text) ?? 0) + n).toString();

  Widget _sideButton(Side s, String label, Color color) {
    final sel = _side == s;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _side = s),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: sel ? color : Colors.transparent, borderRadius: BorderRadius.circular(14)),
          child: Text(label,
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5, color: sel ? Ink.bg : Ink.muted)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final isBuy = _side == Side.buy;
    final color = isBuy ? kUp : kDown;

    return Scaffold(
      appBar: AppBar(title: Text('${isBuy ? 'Buy' : 'Sell'} $_symbol')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            value: _symbol,
            decoration: const InputDecoration(labelText: 'Stock'),
            items: [for (final s in kStocks) DropdownMenuItem(value: s.symbol, child: Text('${s.symbol} — ${s.name}'))],
            onChanged: (v) => setState(() => _symbol = v ?? _symbol),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(color: Ink.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: Ink.line)),
            child: Row(children: [_sideButton(Side.buy, 'BUY', kUp), _sideButton(Side.sell, 'SELL', kDown)]),
          ),
          const SizedBox(height: 16),
          // Everything price-dependent lives inside this builder so LTP,
          // projected value and validation refresh on every tick.
          ListenableBuilder(
            listenable: Listenable.merge([scope.feed.quote(_symbol), scope.portfolio, _qty]),
            builder: (context, _) {
              final q = scope.feed.quote(_symbol).value;
              final qty = parseQuantity(_qty.text);
              final value = qty == null ? null : qty * q.ltp;
              final error = _qty.text.isEmpty ? null : scope.portfolio.validate(_side, _symbol, _qty.text, q.ltp);
              final valid = scope.portfolio.validate(_side, _symbol, _qty.text, q.ltp) == null;
              final maxQty = isBuy ? (q.ltp == 0 ? 0 : scope.portfolio.balance ~/ q.ltp) : scope.portfolio.heldQty(_symbol);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      decoration: BoxDecoration(color: Ink.surface, border: Border.all(color: Ink.line), borderRadius: BorderRadius.circular(22)),
                      child: FlashBuilder(
                        quote: scope.feed.quote(_symbol),
                        builder: (_, q) => Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  const Text('LTP', style: TextStyle(color: Ink.muted, fontWeight: FontWeight.w600)),
                                  Text(formatPaise(q.ltp),
                                      style: kTab.copyWith(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -1)),
                                ]),
                                ChangePill(q: q, showAbs: true),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(height: 56, child: LiveSpark(quote: scope.feed.quote(_symbol), fill: true)),
                          ]),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _qty,
                    keyboardType: TextInputType.number,
                    // No filter on purpose: invalid input (e.g. "-1", "2.5") is
                    // allowed to be typed and is reported via the inline error.
                    inputFormatters: [LengthLimitingTextInputFormatter(12)],
                    style: kTab.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      labelText: 'Quantity',
                      errorText: error,
                      errorMaxLines: 3,
                      helperText: isBuy ? 'Max affordable: $maxQty' : 'You hold: $maxQty',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, children: [
                    for (final n in const [1, 5, 10])
                      ActionChip(label: Text('+$n'), onPressed: () => _addQty(n)),
                    ActionChip(label: const Text('Max'), onPressed: () => _qty.text = maxQty.toString()),
                  ]),
                  const SizedBox(height: 16),
                  SurfaceCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Column(children: [
                      _line('Order value', value == null ? '—' : formatPaise(value)),
                      _line(isBuy ? 'Available balance' : 'Holdings value',
                          isBuy ? formatPaise(scope.portfolio.balance) : formatPaise(scope.portfolio.heldQty(_symbol) * q.ltp)),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Ink.bg,
                      disabledBackgroundColor: Ink.surfaceHi,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                    onPressed: valid ? _submit : null,
                    child: Text(isBuy ? 'Place BUY order' : 'Place SELL order'),
                  ),
                  const SizedBox(height: 8),
                  const Text('Market order: executes at the LTP at the moment you tap submit.',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Ink.muted)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _line(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(l, style: const TextStyle(color: Ink.muted)),
      Text(v, style: kTab.copyWith(fontWeight: FontWeight.w700)),
    ]),
  );
}

class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final buy = order.side == Side.buy;
    return Scaffold(
      appBar: AppBar(title: const Text('Order confirmed'), automaticallyImplyLeading: false),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(color: kUp.withValues(alpha: 0.15), shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded, color: kUp, size: 56),
            ),
            const SizedBox(height: 16),
            Text('${buy ? 'Bought' : 'Sold'} ${order.qty} × ${order.symbol}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            const SizedBox(height: 20),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(children: [
                _row('Executed price', formatPaise(order.price)),
                _row('Order value', formatPaise(order.value)),
                _row('Order ID', order.id),
                ListenableBuilder(
                  listenable: scope.portfolio,
                  builder: (_, __) => _row('Wallet balance', formatPaise(scope.portfolio.balance)),
                ),
              ]),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(l, style: TextStyle(color: Ink.muted)),
      Text(v, style: kTab.copyWith(fontWeight: FontWeight.w700)),
    ]),
  );
}
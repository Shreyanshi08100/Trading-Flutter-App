import 'package:flutter/material.dart' hide Ink;
import 'package:flutter/foundation.dart';

import '../core/money.dart';
import '../data/market_feed.dart';
import 'app_theme.dart';

const kUp = Color(0xFF2FD08A);
const kDown = Color(0xFFFF5C73);

Color changeColor(BuildContext context, int v) => v > 0 ? kUp : (v < 0 ? kDown : Ink.muted);

const kTab = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

/// Listens to ONE symbol's quote and rebuilds only its own subtree on a tick,
/// with a brief green/red background flash that fades out.
class FlashBuilder extends StatefulWidget {
  const FlashBuilder({super.key, required this.quote, required this.builder});
  final ValueListenable<Quote> quote;
  final Widget Function(BuildContext context, Quote q) builder;

  @override
  State<FlashBuilder> createState() => _FlashBuilderState();
}

class _FlashBuilderState extends State<FlashBuilder> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 600), value: 1);
  late Quote _q = widget.quote.value;

  @override
  void initState() {
    super.initState();
    widget.quote.addListener(_onTick);
  }

  @override
  void didUpdateWidget(FlashBuilder old) {
    super.didUpdateWidget(old);
    if (old.quote != widget.quote) {
      old.quote.removeListener(_onTick);
      widget.quote.addListener(_onTick);
      _q = widget.quote.value;
    }
  }

  void _onTick() {
    setState(() => _q = widget.quote.value);
    if (_q.dir != 0) _c.forward(from: 0);
  }

  @override
  void dispose() {
    widget.quote.removeListener(_onTick);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final flash = (_q.dir >= 0 ? kUp : kDown).withValues(alpha: 0.2);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) => DecoratedBox(
          decoration: BoxDecoration(
            color: Color.lerp(flash, Colors.transparent, Curves.easeOut.transform(_c.value)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: child,
        ),
        child: widget.builder(context, _q),
      ),
    );
  }
}

/// Direction pill: arrow + percentage move.
class ChangePill extends StatelessWidget {
  const ChangePill({super.key, required this.q, this.showAbs = false});
  final Quote q;
  final bool showAbs;

  @override
  Widget build(BuildContext context) {
    final c = changeColor(context, q.change);
    final icon = q.change > 0 ? Icons.arrow_drop_up : (q.change < 0 ? Icons.arrow_drop_down : Icons.remove);
    final label = showAbs
        ? '${formatPaise(q.change, showSign: true, symbol: false)}  ${formatBps(q.changeBps)}'
        : formatBps(q.changeBps);
    return Container(
      padding: const EdgeInsets.fromLTRB(2, 2, 8, 2),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 18, color: c),
        Text(label, style: kTab.copyWith(fontSize: 12, fontWeight: FontWeight.w700, color: c)),
      ]),
    );
  }
}

/// Price column used by Watchlist and Market rows.
class PriceColumn extends StatelessWidget {
  const PriceColumn({super.key, required this.q});
  final Quote q;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(formatPaise(q.ltp, symbol: false), style: kTab.copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          ChangePill(q: q),
        ],
      ),
    );
  }
}

/// Tinted monogram avatar; hue derived from the symbol so each stock is recognisable.
class StockAvatar extends StatelessWidget {
  const StockAvatar(this.symbol, {super.key, this.size = 40});
  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) {
    var h = 0;
    for (final u in symbol.codeUnits) {
      h = (h * 31 + u) % 360;
    }
    final base = HSLColor.fromAHSL(1, h.toDouble(), 0.6, 0.7).toColor();
    final text = symbol.length >= 2 ? symbol.substring(0, 2) : symbol;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: base.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(size * 0.32)),
      child: Text(text, style: TextStyle(color: base, fontWeight: FontWeight.w800, fontSize: size * 0.36)),
    );
  }
}

/// Plain card surface used across screens.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.radius = 20});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Ink.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Ink.line),
    ),
    child: child,
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.subtitle, this.action});
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(color: Ink.accent.withValues(alpha: 0.12), shape: BoxShape.circle),
          child: Icon(icon, size: 38, color: Ink.accent),
        ),
        const SizedBox(height: 16),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, textAlign: TextAlign.center, style: const TextStyle(color: Ink.muted)),
        ],
        if (action != null) ...[const SizedBox(height: 16), action!],
      ]),
    ),
  );
}

/// Draws a line (with soft fill) through [values].
class SparkLine extends StatelessWidget {
  const SparkLine({super.key, required this.values, required this.color, this.stroke = 1.8, this.fill = true});
  final List<double> values;
  final Color color;
  final double stroke;
  final bool fill;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: Size.infinite, painter: _SparkPainter(values, color, stroke, fill)),
  );
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.v, this.color, this.stroke, this.fill);
  final List<double> v;
  final Color color;
  final double stroke;
  final bool fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || v.isEmpty) return;
    final lo = v.reduce((a, b) => a < b ? a : b);
    final hi = v.reduce((a, b) => a > b ? a : b);
    final range = hi - lo;
    const pad = 3.0;
    double y(double x) => range == 0 ? size.height / 2 : size.height - pad - (x - lo) / range * (size.height - pad * 2);
    final n = v.length;
    final path = Path();
    if (n < 2) {
      path.moveTo(0, y(v.first));
      path.lineTo(size.width, y(v.first));
    } else {
      for (var i = 0; i < n; i++) {
        final px = i / (n - 1) * size.width;
        i == 0 ? path.moveTo(px, y(v[i])) : path.lineTo(px, y(v[i]));
      }
    }
    if (fill) {
      final area = Path.from(path)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) => true;
}

/// Sparkline of the last ~40 ticks of one symbol (kept locally while mounted).
class LiveSpark extends StatefulWidget {
  const LiveSpark({super.key, required this.quote, this.fill = false});
  final ValueListenable<Quote> quote;
  final bool fill;

  @override
  State<LiveSpark> createState() => _LiveSparkState();
}

class _LiveSparkState extends State<LiveSpark> {
  late final List<double> _v = [widget.quote.value.ltp.toDouble()];

  @override
  void initState() {
    super.initState();
    widget.quote.addListener(_on);
  }

  @override
  void didUpdateWidget(LiveSpark old) {
    super.didUpdateWidget(old);
    if (old.quote != widget.quote) {
      old.quote.removeListener(_on);
      widget.quote.addListener(_on);
      _v
        ..clear()
        ..add(widget.quote.value.ltp.toDouble());
    }
  }

  void _on() => setState(() {
    _v.add(widget.quote.value.ltp.toDouble());
    if (_v.length > 40) _v.removeAt(0);
  });

  @override
  void dispose() {
    widget.quote.removeListener(_on);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final up = _v.last >= _v.first;
    return SparkLine(values: _v, color: up ? kUp : kDown, fill: widget.fill);
  }
}
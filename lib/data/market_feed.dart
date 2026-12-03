import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/stocks.dart';

/// Immutable price snapshot. Prices are integer paise.
class Quote {
  final String symbol;
  final int ltp;
  final int prevClose;
  final int dir; // +1 up, -1 down, 0 unchanged on the last tick
  const Quote(this.symbol, this.ltp, this.prevClose, this.dir);

  int get change => ltp - prevClose;
  int get changeBps => prevClose == 0 ? 0 : (change * 10000 / prevClose).round();
}

/// Mock market-data feed: the single source of price data for the whole app.
///
/// One [ValueNotifier<Quote>] per symbol. UI binds by symbol (never by list
/// index) so reordering/removing rows can never show a stale tick, and two
/// lists containing the same stock always show identical prices.
class MarketFeed {
  MarketFeed({int ticksPerSecPerStock = defaultTicksPerSec, int? seed})
      : tickRate = ValueNotifier<int>(ticksPerSecPerStock),
        _rng = Random(seed) {
    for (final s in kStocks) {
      _quotes[s.symbol] = ValueNotifier(Quote(s.symbol, s.startPaise, s.startPaise, 0));
      _acc[s.symbol] = 0;
    }
  }

  static const defaultTicksPerSec = 2; // per stock
  static const _step = Duration(milliseconds: 50);
  static const _volatility = 0.0006; // max move per tick (fraction of price)
  static const _tickSize = 5; // paise

  /// Configurable tick rate (ticks / second / stock). Try 1, 2, 5, 10, 20.
  final ValueNotifier<int> tickRate;

  final Random _rng;
  final Map<String, ValueNotifier<Quote>> _quotes = {};
  final Map<String, double> _acc = {};
  Timer? _timer;

  ValueListenable<Quote> quote(String symbol) => _quotes[symbol]!;
  int ltp(String symbol) => _quotes[symbol]!.value.ltp;
  bool get running => _timer != null;

  void start() {
    _timer ??= Timer.periodic(_step, (_) => _tick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _tick() {
    final perStep = tickRate.value * (_step.inMilliseconds / 1000.0);
    for (final sym in _quotes.keys) {
      var a = _acc[sym]! + perStep * (0.5 + _rng.nextDouble()); // jitter
      while (a >= 1) {
        a -= 1;
        _emit(sym);
      }
      _acc[sym] = a;
    }
  }

  void _emit(String sym) {
    final n = _quotes[sym]!;
    final q = n.value;
    final raw = (_rng.nextDouble() - 0.5) * 2 * _volatility * q.ltp;
    var move = (raw / _tickSize).round() * _tickSize;
    if (move == 0) move = _rng.nextBool() ? _tickSize : -_tickSize;
    final next = max(100, q.ltp + move);
    final dir = next > q.ltp ? 1 : (next < q.ltp ? -1 : 0);
    n.value = Quote(sym, next, q.prevClose, dir);
  }

  void dispose() {
    stop();
    for (final n in _quotes.values) {
      n.dispose();
    }
    tickRate.dispose();
  }
}

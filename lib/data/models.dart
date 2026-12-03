enum Side { buy, sell }

class Holding {
  final String symbol;
  final int qty;
  final int totalCost; // paise, total invested for current qty
  const Holding(this.symbol, this.qty, this.totalCost);

  /// Display-only average cost (paise), rounded.
  int get avgCost => qty == 0 ? 0 : (totalCost / qty).round();

  Map<String, dynamic> toJson() => {'s': symbol, 'q': qty, 'c': totalCost};
  factory Holding.fromJson(Map<String, dynamic> j) =>
      Holding(j['s'] as String, j['q'] as int, j['c'] as int);
}

class Order {
  final String id;
  final String symbol;
  final Side side;
  final int qty;
  final int price; // paise, LTP at submission
  final DateTime time;
  const Order(this.id, this.symbol, this.side, this.qty, this.price, this.time);

  int get value => qty * price;

  Map<String, dynamic> toJson() => {
        'id': id,
        's': symbol,
        'side': side.name,
        'q': qty,
        'p': price,
        't': time.millisecondsSinceEpoch,
      };
  factory Order.fromJson(Map<String, dynamic> j) => Order(
        j['id'] as String,
        j['s'] as String,
        Side.values.byName(j['side'] as String),
        j['q'] as int,
        j['p'] as int,
        DateTime.fromMillisecondsSinceEpoch(j['t'] as int),
      );
}

class Watchlist {
  final String id;
  String name;
  final List<String> symbols;
  Watchlist(this.id, this.name, this.symbols);

  Map<String, dynamic> toJson() => {'id': id, 'n': name, 'syms': symbols};
  factory Watchlist.fromJson(Map<String, dynamic> j) => Watchlist(
        j['id'] as String,
        j['n'] as String,
        List<String>.from(j['syms'] as List),
      );
}

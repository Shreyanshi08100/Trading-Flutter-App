import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/money.dart';
import '../data/models.dart';

/// Wallet, holdings and order history. Money in integer paise.
class PortfolioStore extends ChangeNotifier {
  PortfolioStore(this._prefs);
  final SharedPreferences _prefs;

  static const startingBalance = 1000000 * 100; // ₹10,00,000
  static const _kBalance = 'balance_v1';
  static const _kHoldings = 'holdings_v1';
  static const _kOrders = 'orders_v1';

  int balance = startingBalance;
  final Map<String, Holding> holdings = {};
  final List<Order> orders = []; // newest first

  void load() {
    balance = _prefs.getInt(_kBalance) ?? startingBalance;
    try {
      final h = _prefs.getString(_kHoldings);
      if (h != null) {
        for (final e in jsonDecode(h) as List) {
          final x = Holding.fromJson(e as Map<String, dynamic>);
          holdings[x.symbol] = x;
        }
      }
      final o = _prefs.getString(_kOrders);
      if (o != null) {
        orders.addAll((jsonDecode(o) as List).map((e) => Order.fromJson(e as Map<String, dynamic>)));
      }
    } catch (_) {
      holdings.clear();
      orders.clear();
    }
  }

  int heldQty(String symbol) => holdings[symbol]?.qty ?? 0;

  /// Returns an error message or null when the order is valid.
  String? validate(Side side, String symbol, String qtyText, int ltp) {
    final qty = parseQuantity(qtyText);
    if (qty == null) {
      return qtyText.trim().isEmpty
          ? 'Enter a quantity'
          : 'Quantity must be a whole number greater than 0';
    }
    if (side == Side.buy) {
      final value = qty * ltp;
      if (value > balance) {
        return 'Insufficient balance: need ${formatPaise(value)}, '
            'available ${formatPaise(balance)}';
      }
    } else {
      final held = heldQty(symbol);
      if (qty > held) {
        return held == 0
            ? 'You do not hold any $symbol to sell'
            : 'Cannot sell $qty: you hold only $held';
      }
    }
    return null;
  }

  /// Executes a market order at [ltp] (the price at the moment of submission).
  /// Throws [StateError] with a user-facing message if invalid.
  Order placeOrder(Side side, String symbol, String qtyText, int ltp) {
    final err = validate(side, symbol, qtyText, ltp);
    if (err != null) throw StateError(err);
    final qty = parseQuantity(qtyText)!;
    final value = qty * ltp;
    final cur = holdings[symbol];

    if (side == Side.buy) {
      balance -= value;
      holdings[symbol] = Holding(symbol, (cur?.qty ?? 0) + qty, (cur?.totalCost ?? 0) + value);
    } else {
      balance += value;
      final remaining = cur!.qty - qty;
      if (remaining == 0) {
        holdings.remove(symbol);
      } else {
        // Remove cost proportionally so average cost is unchanged by a sell.
        final costRemoved = (cur.totalCost * qty / cur.qty).round();
        holdings[symbol] = Holding(symbol, remaining, cur.totalCost - costRemoved);
      }
    }

    final now = DateTime.now();
    final order = Order(now.microsecondsSinceEpoch.toString(), symbol, side, qty, ltp, now);
    orders.insert(0, order);
    _save();
    notifyListeners();
    return order;
  }

  void _save() {
    _prefs.setInt(_kBalance, balance);
    _prefs.setString(_kHoldings, jsonEncode(holdings.values.map((e) => e.toJson()).toList()));
    _prefs.setString(_kOrders, jsonEncode(orders.map((e) => e.toJson()).toList()));
  }
}

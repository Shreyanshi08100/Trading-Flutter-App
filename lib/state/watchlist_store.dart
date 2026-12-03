import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';

class WatchlistStore extends ChangeNotifier {
  WatchlistStore(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'watchlists_v1';

  final List<Watchlist> lists = [];

  void load() {
    final raw = _prefs.getString(_key);
    if (raw == null) {
      lists.add(Watchlist(_newId(), 'My Watchlist', ['RELIANCE', 'TCS', 'INFY']));
      _save();
      return;
    }
    try {
      lists
        ..clear()
        ..addAll((jsonDecode(raw) as List).map((e) => Watchlist.fromJson(e as Map<String, dynamic>)));
    } catch (_) {
      lists.clear(); // corrupted data: start clean instead of crashing
    }
  }

  Watchlist? byId(String? id) {
    for (final l in lists) {
      if (l.id == id) return l;
    }
    return null;
  }

  String create(String name) {
    final w = Watchlist(_newId(), name.trim(), []);
    lists.add(w);
    _changed();
    return w.id;
  }

  void rename(String id, String name) {
    byId(id)?.name = name.trim();
    _changed();
  }

  void delete(String id) {
    lists.removeWhere((l) => l.id == id);
    _changed();
  }

  void addSymbol(String id, String symbol) {
    final w = byId(id);
    if (w == null || w.symbols.contains(symbol)) return;
    w.symbols.add(symbol);
    _changed();
  }

  void removeSymbol(String id, String symbol) {
    byId(id)?.symbols.remove(symbol);
    _changed();
  }

  void reorder(String id, int oldIndex, int newIndex) {
    final w = byId(id);
    if (w == null) return;
    if (newIndex > oldIndex) newIndex -= 1;
    final s = w.symbols.removeAt(oldIndex);
    w.symbols.insert(newIndex, s);
    _changed();
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  void _save() => _prefs.setString(_key, jsonEncode(lists.map((e) => e.toJson()).toList()));

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();
}

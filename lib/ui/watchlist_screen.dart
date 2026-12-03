import 'package:flutter/material.dart' hide Ink;

import '../core/stocks.dart';
import 'app_scope.dart';
import 'app_theme.dart';
import 'live_widgets.dart';
import 'stock_row.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});
  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  String? _selectedId;

  Future<String?> _askName(String title, {String initial = ''}) {
    final ctrl = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 30,
          decoration: const InputDecoration(hintText: 'Watchlist name'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('Save')),
        ],
      ),
    );
  }

  Future<void> _create() async {
    final store = AppScope.of(context).watchlists;
    final name = (await _askName('New watchlist'))?.trim();
    if (name == null || name.isEmpty) return;
    setState(() => _selectedId = store.create(name));
  }

  Future<void> _rename(String id, String current) async {
    final store = AppScope.of(context).watchlists;
    final name = (await _askName('Rename watchlist', initial: current))?.trim();
    if (name == null || name.isEmpty) return;
    store.rename(id, name);
  }

  Future<void> _delete(String id, String name) async {
    final store = AppScope.of(context).watchlists;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete watchlist?'),
        content: Text('"$name" will be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) store.delete(id);
  }

  void _pickStocks(String listId) {
    final store = AppScope.of(context).watchlists;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListenableBuilder(
        listenable: store,
        builder: (ctx, _) {
          final have = store.byId(listId)?.symbols ?? const <String>[];
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                const ListTile(title: Text('Add stocks', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
                for (final s in kStocks)
                  ListTile(
                    leading: StockAvatar(s.symbol, size: 36),
                    title: Text(s.symbol, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(s.name),
                    trailing: have.contains(s.symbol)
                        ? const Icon(Icons.check_circle, color: kUp)
                        : const Icon(Icons.add_circle_outline, color: Ink.accent),
                    onTap: have.contains(s.symbol) ? null : () => store.addSymbol(listId, s.symbol),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).watchlists;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final current = store.byId(_selectedId) ?? (store.lists.isEmpty ? null : store.lists.first);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Watchlists'),
            actions: [
              if (current != null)
                PopupMenuButton<String>(
                  onSelected: (v) => v == 'rename' ? _rename(current.id, current.name) : _delete(current.id, current.name),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'rename', child: Text('Rename')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
            ],
          ),
          floatingActionButton: current == null
              ? null
              : FloatingActionButton.extended(
            onPressed: () => _pickStocks(current.id),
            icon: const Icon(Icons.add),
            label: const Text('Add stock', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          body: current == null
              ? EmptyState(
            icon: Icons.star_border,
            title: 'No watchlists yet',
            subtitle: 'Group the stocks you follow in one place',
            action: FilledButton(onPressed: _create, child: const Text('Create watchlist')),
          )
              : Column(
            children: [
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    for (final l in store.lists)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(l.name),
                          selected: l.id == current.id,
                          onSelected: (_) => setState(() => _selectedId = l.id),
                        ),
                      ),
                    ActionChip(avatar: const Icon(Icons.add, size: 18), label: const Text('New'), onPressed: _create),
                  ],
                ),
              ),
              Expanded(
                child: current.symbols.isEmpty
                    ? const EmptyState(
                    icon: Icons.inbox_outlined,
                    title: 'This watchlist is empty',
                    subtitle: 'Tap "Add stock" to get started')
                    : ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: current.symbols.length,
                  onReorder: (o, n) => store.reorder(current.id, o, n),
                  itemBuilder: (ctx, i) {
                    final sym = current.symbols[i];
                    return Padding(
                      key: ValueKey('${current.id}:$sym'),
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Dismissible(
                          key: ValueKey('swipe:${current.id}:$sym'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: kDown,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (_) => store.removeSymbol(current.id, sym),
                          child: StockRow(
                            symbol: sym,
                            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                              IconButton(
                                tooltip: 'Remove',
                                visualDensity: VisualDensity.compact,
                                icon: Icon(Icons.remove_circle_outline, size: 20, color: Ink.muted),
                                onPressed: () => store.removeSymbol(current.id, sym),
                              ),
                              ReorderableDragStartListener(
                                  index: i, child: const Icon(Icons.drag_indicator, color: Ink.muted)),
                            ]),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
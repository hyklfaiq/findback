import 'package:findback/data/items.dart';
import 'package:findback/models/item.dart';
import 'package:findback/screens/item_detail_screen.dart';
import 'package:findback/screens/report_screen.dart';
import 'package:findback/services/item_storage.dart';
import 'package:findback/widgets/status_badge.dart';
import 'package:flutter/material.dart';

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';

  // late List<Item> _items;
  List<Item> _items = [];
  bool _isLoading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    // _items = List.of(sampleItems);
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final savedItems = await ItemStorage.loadItems();

      if (!mounted) return;

      setState(() {
        _items = savedItems ?? List.of(sampleItems);
        _isLoading = false;
        _loadFailed = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _loadFailed = true;
      });

      _showMessage('Failed to load items');
    }
  }

  Future<void> _pendingSave = Future<void>.value();

  Future<bool> _saveItems() async {
    final snapshot = List<Item>.of(_items);

    final save = _pendingSave.then((_) => ItemStorage.saveItems(snapshot));

    _pendingSave = save.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {},
    );

    try {
      await save;
      return true;
    } catch (e) {
      if (mounted) {
        _showMessage('Failed to save items');
      }
      return false;
    }
  }

  void _showMessage(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          action: action,
          // Close by itself even when it has an Undo button
          persist: false,
          duration: const Duration(seconds: 4),
        ),
      );
  }

  // Add: open the form and put the new item at the top of the list
  Future<void> _addItem() async {
    final newItem = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (_) => const ReportScreen()),
    );

    // null means the user closed the form without saving
    if (newItem == null || !mounted) return;

    setState(() => _items.insert(0, newItem));

    final saved = await _saveItems();

    if (mounted && saved) {
      _showMessage('Report saved');
    }
  }

  // Open the detail screen, which hands back an updated or deleted result
// Open the detail screen, which hands back an updated or deleted result
Future<void> _openItem(Item item) async {
  final result = await Navigator.push<ItemDetailResult>(
    context,
    MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
  );

  if (result == null || !mounted) return;

  final index = _items.indexOf(item);
  if (index == -1) return;

  // Delete item from detail screen
  if (result.isDeleted) {
    setState(() => _items.removeAt(index));

    final saved = await _saveItems();

    if (!mounted || !saved) return;

    _showMessage(
      '${item.name} deleted (${result.deleteReason})',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () async {
          if (!mounted) return;

          setState(() {
            _items.insert(index.clamp(0, _items.length), item);
          });

          await _saveItems();
        },
      ),
    );

    return;
  }

  // Edit item or update its status
  if (result.updatedItem != null) {
    setState(() => _items[index] = result.updatedItem!);

    final saved = await _saveItems();

    if (mounted && saved) {
      _showMessage('Changes saved');
    }
  }
}

  // E4: swipe to delete, with Undo
  // void _deleteItem(Item item) {
  //   final index = _items.indexOf(item);
  //   if (index == -1) return;

  //   setState(() => _items.removeAt(index));

  //   _showMessage(
  //     '${item.name} deleted',
  //     action: SnackBarAction(
  //       label: 'Undo',
  //       onPressed: () {
  //         // Put it back where it was
  //         setState(() => _items.insert(index.clamp(0, _items.length), item));
  //       },
  //     ),
  //   );
  // }
  Future<void> _deleteItem(Item item) async {
    final index = _items.indexOf(item);
    if (index == -1) return;

    setState(() => _items.removeAt(index));

    final saved = await _saveItems();

    if (!mounted || !saved) return;

    _showMessage(
      '${item.name} deleted',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () async {
          setState(() {
            _items.insert(index.clamp(0, _items.length), item);
          });

          await _saveItems();
        },
      ),
    );
  }

  Widget _buildStat(String label, int count, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_loadFailed) {
      return Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () {
              setState(() => _isLoading = true);
              _loadItems();
            },
            child: const Text('Retry loading items'),
          ),
        ),
      );
    }
    // Statistics
    final lostItems = _items.where((item) => item.status == 'Lost').length;
    final foundItems = _items.where((item) => item.status == 'Found').length;
    final returnedItems = _items
        .where((item) => item.status == 'Returned')
        .length;

    // Search and filter
    final shown = _items.where((item) {
      final matchesFilter =
          _selectedFilter == 'All' || item.status == _selectedFilter;

      final query = _searchQuery.toLowerCase();

      final matchesSearch =
          item.name.toLowerCase().contains(query) ||
          item.location.toLowerCase().contains(query);

      return matchesFilter && matchesSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              //logo placeholder
              child: const Icon(Icons.search, size: 22),
            ),
            const SizedBox(width: 10),
            const Text(
              'FindBack',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search items or locations...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          // Filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: ['All', 'Lost', 'Found', 'Returned'].map((filter) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: FilterChip(
                    label: Text(filter),
                    selected: _selectedFilter == filter,
                    onSelected: (value) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ), // Statistics card
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 8,
                ),
                child: Row(
                  children: [
                    _buildStat('Lost', lostItems, Colors.grey),
                    _buildStat('Found', foundItems, Colors.blue),
                    _buildStat('Returned', returnedItems, Colors.green),
                  ],
                ),
              ),
            ),
          ),

          // List header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    'Reported Items (${_items.length})',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  'Swipe left to delete',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          // Items list with temporary status badge using chip
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No items found'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      final item = shown[index];

                      return Dismissible(
                        // Each Item object is unique, so it can be the key
                        key: ObjectKey(item),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => _deleteItem(item),
                        background: Container(
                          color: Theme.of(context).colorScheme.error,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Icon(
                            Icons.delete_outline,
                            color: Theme.of(context).colorScheme.onError,
                          ),
                        ),
                        child: ListTile(
                          tileColor: index.isOdd
                              ? Colors.black.withValues(alpha: 0.03)
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .primaryContainer,
                            child: Icon(
                              Icons.inventory_2_outlined,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer,
                            ),
                          ),
                          title: Text(
                            item.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${item.location} · ${item.date}'),
                          trailing: StatusBadge(status: item.status),
                          onTap: () => _openItem(item),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      // Report item button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addItem,
        icon: const Icon(Icons.add),
        label: const Text('Report Item'),
      ),
    );
  }
}

import 'package:findback/data/items.dart';
import 'package:findback/models/item.dart';
import 'package:findback/screens/item_detail_screen.dart';
import 'package:findback/screens/report_screen.dart';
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

  late List<Item> _items;

  @override
  void initState() {
    super.initState();
    _items = List.of(sampleItems);
  }

  // Opens the add form and puts the saved item at the top of the list
  Future<void> _reportItem() async {
    final newItem = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (_) => const ReportScreen()),
    );

    if (newItem == null || !mounted) return;

    setState(() => _items.insert(0, newItem));
  }

  // Opens the detail screen, which can update or delete the item
  void _openDetails(Item item) {
    final index = _items.indexOf(item);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ItemDetailScreen(
          item: item,
          onUpdate: (updatedItem) {
            setState(() => _items[index] = updatedItem);
          },
          onDelete: () {
            setState(() => _items.removeAt(index));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          ),
          // List header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Reported Items',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Items list with status badge
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No items found'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      final item = shown[index];

                      return ListTile(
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
                        onTap: () => _openDetails(item),
                      );
                    },
                  ),
          ),
        ],
      ),

      // Report item button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _reportItem,
        icon: const Icon(Icons.add),
        label: const Text('Report Item'),
      ),
    );
  }
}

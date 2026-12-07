import 'package:findback/models/item.dart';
import 'package:findback/screens/report_screen.dart';
import 'package:findback/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ItemDetailScreen extends StatelessWidget {
  final Item item;

  const ItemDetailScreen({super.key, required this.item});

  String _nextStatusLabel() {
    switch (item.status.toLowerCase()) {
      case 'lost':
        return 'Mark as Found';
      case 'found':
        return 'Mark as Returned';
      default:
        return 'Already Returned';
    }
  }

  void _copyContact(BuildContext context) {
    if (item.contact.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No contact info available')),
      );
      return;
    }

    Clipboard.setData(ClipboardData(text: item.contact));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Contact copied to clipboard')),
    );
  }

  // Open the form pre-filled with this item. If it is saved, go back to
  // the list and hand it the edited item.
  Future<void> _editItem(BuildContext context) async {
    final edited = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (_) => ReportScreen(item: item)),
    );

    if (edited == null || !context.mounted) return;

    Navigator.pop(context, edited);
  }

  void _showComingSoon(BuildContext context, String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$action will be connected in Milestone 2')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isReturned = item.status.toLowerCase() == 'returned';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Item Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Item title + reused StatusBadge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(width: 12),
                StatusBadge(status: item.status),
              ],
            ),
            const SizedBox(height: 16),

            // Item info card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.description_outlined,
                      label: 'Description',
                      value: item.description,
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      icon: Icons.location_on_outlined,
                      label: 'Location',
                      value: item.location,
                    ),
                    const Divider(height: 24),
                    _DetailRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Date Reported',
                      value: item.date,
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: _DetailRow(
                            icon: Icons.phone_outlined,
                            label: 'Contact',
                            value: item.contact,
                          ),
                        ),
                        if (item.contact.trim().isNotEmpty)
                          TextButton.icon(
                            onPressed: () => _copyContact(context),
                            icon: const Icon(Icons.copy, size: 18),
                            label: const Text('Copy'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Change status button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isReturned
                    ? null
                    : () => _showComingSoon(context, _nextStatusLabel()),
                icon: const Icon(Icons.sync_alt),
                label: Text(_nextStatusLabel()),
              ),
            ),
            const SizedBox(height: 12),

            // Delete & Edit buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                    onPressed: () => _showComingSoon(context, 'Delete'),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _editItem(context),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                value.trim().isEmpty ? 'Not provided' : value,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
import 'package:findback/models/item.dart';
import 'package:findback/screens/report_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DetailScreen extends StatefulWidget {
  final Item item;

  // Tell ItemsScreen to update its list
  final ValueChanged<Item> onUpdate;
  final VoidCallback onDelete;

  const DetailScreen({
    super.key,
    required this.item,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  static const _statuses = ['Lost', 'Found', 'Returned'];

  late Item _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  // Lost -> Found -> Returned, null when there is no next status
  String? get _nextStatus {
    final next = _statuses.indexOf(_item.status) + 1;
    return next < _statuses.length ? _statuses[next] : null;
  }

  void _updateItem(Item item) {
    setState(() => _item = item);
    widget.onUpdate(item);
  }

  Future<void> _copyContact() async {
    await Clipboard.setData(ClipboardData(text: _item.contact));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Contact copied')),
    );
  }

  Future<void> _editItem() async {
    final updatedItem = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (_) => ReportScreen(item: _item)),
    );

    if (updatedItem == null || !mounted) return;

    _updateItem(updatedItem);
  }

  Future<void> _changeStatus(String status) async {
    final confirmed = await _confirm(
      title: 'Mark as $status?',
      message: '"${_item.name}" will be marked as $status.',
      action: 'Confirm',
    );

    if (!confirmed || !mounted) return;

    _updateItem(_item.copyWith(status: status));
  }

  Future<void> _deleteItem() async {
    final confirmed = await _confirm(
      title: 'Delete this report?',
      message: '"${_item.name}" will be removed from the list.',
      action: 'Delete',
    );

    if (!confirmed || !mounted) return;

    widget.onDelete();
    Navigator.pop(context);
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(action),
          ),
        ],
      ),
    );

    // null when the dialog is dismissed by tapping outside
    return confirmed ?? false;
  }

  // One row in the info card, e.g. "Location / KICT Lab 1"
  Widget _infoRow(IconData icon, String label, String value, {Widget? button}) {
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      leading: Icon(icon),
      title: Text(label, style: textTheme.bodySmall),
      subtitle: Text(value, style: textTheme.bodyLarge),
      trailing: button,
    );
  }

  // One step in the status card: a dot joined to its neighbours by lines
  Widget _statusStep(int index) {
    final colors = Theme.of(context).colorScheme;
    final current = _statuses.indexOf(_item.status);
    final reached = index <= current;

    Widget line({required bool visible, required bool active}) {
      return Expanded(
        child: Container(
          height: 2,
          color: !visible
              ? Colors.transparent
              : active
              ? colors.primary
              : colors.outlineVariant,
        ),
      );
    }

    return Expanded(
      child: Column(
        children: [
          Row(
            children: [
              line(visible: index > 0, active: reached),
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: reached ? colors.primary : null,
                  border: Border.all(
                    width: 2,
                    color: reached ? colors.primary : colors.outlineVariant,
                  ),
                ),
              ),
              line(
                visible: index < _statuses.length - 1,
                active: index < current,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _statuses[index],
            style: TextStyle(
              fontWeight: index == current ? FontWeight.bold : null,
              color: reached ? colors.onSurface : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final nextStatus = _nextStatus;

    // Same shape as the Save Report button in ReportScreen
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Item Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            // Details
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Status badge
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        label: Text(_item.status),
                        backgroundColor: colors.primaryContainer,
                        labelStyle: TextStyle(color: colors.onPrimaryContainer),
                        side: BorderSide.none,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Name and description
                    Text(
                      _item.name,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_item.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        _item.description,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // Location, date and contact
                    Card.outlined(
                      margin: EdgeInsets.zero,
                      child: Column(
                        children: [
                          _infoRow(
                            Icons.location_on_outlined,
                            'Location',
                            _item.location,
                          ),
                          const Divider(height: 1, indent: 16, endIndent: 16),
                          _infoRow(
                            Icons.calendar_today_outlined,
                            'Date reported',
                            _item.date,
                          ),
                          const Divider(height: 1, indent: 16, endIndent: 16),
                          _infoRow(
                            Icons.phone_outlined,
                            'Contact',
                            _item.contact,
                            button: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                shape: buttonShape,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                              onPressed: _copyContact,
                              icon: const Icon(Icons.copy, size: 16),
                              label: const Text('Copy'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Status progress
                    Card.outlined(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Status',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                for (var i = 0; i < _statuses.length; i++)
                                  _statusStep(i),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Status, delete and edit buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      minimumSize: const Size.fromHeight(50),
                      shape: buttonShape,
                    ),
                    // Disabled once the item has been returned
                    onPressed: nextStatus == null
                        ? null
                        : () => _changeStatus(nextStatus),
                    child: Text(
                      nextStatus == null
                          ? 'Already Returned'
                          : 'Mark as $nextStatus',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.error,
                            side: BorderSide(color: colors.error),
                            minimumSize: const Size.fromHeight(48),
                            shape: buttonShape,
                          ),
                          onPressed: _deleteItem,
                          child: const Text('Delete'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            shape: buttonShape,
                          ),
                          onPressed: _editItem,
                          child: const Text('Edit'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Status change and delete both ask to confirm',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

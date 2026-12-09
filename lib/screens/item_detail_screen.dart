import 'package:findback/models/item.dart';
import 'package:findback/screens/report_screen.dart';
import 'package:findback/widgets/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Returned to ItemsScreen so it knows whether the item was updated or deleted.
class ItemDetailResult {
  final Item? updatedItem;
  final String? deleteReason;

  const ItemDetailResult.updated(this.updatedItem) : deleteReason = null;
  const ItemDetailResult.deleted(this.deleteReason) : updatedItem = null;

  bool get isDeleted => deleteReason != null;
}

class ItemDetailScreen extends StatefulWidget {
  final Item item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  static const _deleteReasons = [
    'Item already found / returned',
    'Duplicate report',
    'Posted by mistake',
    'Other (please specify)',
  ];

  late Item _item;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  String? _nextStatus() {
    switch (_item.status.toLowerCase()) {
      case 'lost':
        return 'Found';
      case 'found':
        return 'Returned';
      default:
        return null;
    }
  }

  String _nextStatusLabel() {
    final next = _nextStatus();
    if (next == null) return 'Already Returned';
    return 'Mark as $next';
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // E6: Copy contact to clipboard
  void _copyContact() {
    if (_item.contact.trim().isEmpty) {
      _showSnack('No contact info available');
      return;
    }

    Clipboard.setData(ClipboardData(text: _item.contact));
    _showSnack('Contact copied to clipboard');
  }

  // E6: Copy full item details to clipboard
  Future<void> _copyItemDetails() async {
    final details = [
      'FindBack – Item Details',
      '',
      'Item: ${_item.name}',
      'Location: ${_item.location}',
      'Date Reported: ${_item.date}',
      'Status: ${_item.status}',
      'Description: ${_item.description.trim().isEmpty ? 'Not provided' : _item.description}',
      'Contact: ${_item.contact.trim().isEmpty ? 'Not provided' : _item.contact}',
    ].join('\n');

    try {
      await Clipboard.setData(ClipboardData(text: details));

      if (!mounted) return;

      _showSnack('Item details copied to clipboard');
    } catch (e) {
      if (!mounted) return;

      _showSnack('Failed to copy item details');
    }
  }

  // Change status flow + confirmation dialog
  Future<void> _confirmStatusChange() async {
    final nextStatus = _nextStatus();
    if (nextStatus == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Mark as $nextStatus?'),
        content: Text(
          'Change status of "${_item.name}" from ${_item.status} to $nextStatus?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _item = _item.copyWith(status: nextStatus);
      _hasChanges = true;
    });
    _showSnack('Status updated to $nextStatus');
  }

  // Edit button: open ReportScreen pre-filled with _item
  Future<void> _editItem() async {
    final edited = await Navigator.push<Item>(
      context,
      MaterialPageRoute(builder: (_) => ReportScreen(item: _item)),
    );

    if (edited == null || !mounted) return;

    setState(() {
      _item = edited;
      _hasChanges = true;
    });
    _showSnack('Report updated');
  }

  // Delete confirmation dialog with reason selection
  Future<void> _confirmDelete() async {
    String? selectedReason;
    String customReason = '';

    final finalReason = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isOther = selectedReason == 'Other (please specify)';
            final isFoundReason =
                selectedReason == 'Item already found / returned';
            final canDelete =
                selectedReason != null &&
                (!isOther || customReason.trim().isNotEmpty);

            return AlertDialog(
              title: const Text('Delete Report'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Why are you deleting "${_item.name}"?',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),

                    // Reason options
                    ..._deleteReasons.map((reason) {
                      final isSelected = selectedReason == reason;
                      return InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          setDialogState(() => selectedReason = reason);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Icon(
                                isSelected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                size: 20,
                                color: isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.grey.shade600,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  reason,
                                  style: TextStyle(
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    // Helpful tip if user says item was found/returned
                    if (isFoundReason)
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer
                              .withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Tip: You can also use "Mark as Returned" to keep this item in campus stats.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),

                    // Custom reason field when "Other" is picked
                    if (isOther)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: TextField(
                          autofocus: true,
                          onChanged: (value) {
                            setDialogState(() => customReason = value);
                          },
                          decoration: const InputDecoration(
                            hintText: 'Enter your reason...',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  ),
                  onPressed: canDelete
                      ? () {
                          final reasonText = isOther
                              ? customReason.trim()
                              : selectedReason!;
                          Navigator.pop(dialogContext, reasonText);
                        }
                      : null,
                  child: const Text('Confirm Delete'),
                ),
              ],
            );
          },
        );
      },
    );

    if (finalReason == null || !mounted) return;

    // Pop back to ItemsScreen with the delete result & reason
    Navigator.pop(context, ItemDetailResult.deleted(finalReason));
  }

  @override
  Widget build(BuildContext context) {
    final isReturned = _nextStatus() == null;

    // Ensures pressing Back (AppBar or phone gesture) returns any edits/status updates
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pop(
          context,
          _hasChanges ? ItemDetailResult.updated(_item) : null,
        );
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Item Details')),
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
                      _item.name,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusBadge(status: _item.status),
                ],
              ),
              const SizedBox(height: 16),

              // Visual status timeline: Lost -> Found -> Returned
              _StatusTimeline(status: _item.status),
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
                        value: _item.description,
                      ),
                      const Divider(height: 24),
                      _DetailRow(
                        icon: Icons.location_on_outlined,
                        label: 'Location',
                        value: _item.location,
                      ),
                      const Divider(height: 24),
                      _DetailRow(
                        icon: Icons.calendar_today_outlined,
                        label: 'Date Reported',
                        value: _item.date,
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: _DetailRow(
                              icon: Icons.phone_outlined,
                              label: 'Contact',
                              value: _item.contact,
                            ),
                          ),
                          if (_item.contact.trim().isNotEmpty)
                            TextButton.icon(
                              onPressed: _copyContact,
                              icon: const Icon(Icons.copy, size: 18),
                              label: const Text('Copy'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // E6: Copy full item details
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _copyItemDetails,
                  icon: const Icon(Icons.copy_all_outlined),
                  label: const Text('Copy Item Details'),
                ),
              ),

              const SizedBox(height: 24),

              // Change status button

              // Change status button
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isReturned ? null : _confirmStatusChange,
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
                      onPressed: _confirmDelete,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _editItem,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  final String status;

  const _StatusTimeline({required this.status});

  int _currentStep() {
    switch (status.toLowerCase()) {
      case 'found':
        return 1;
      case 'returned':
        return 2;
      case 'lost':
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _currentStep();
    final activeColor = Theme.of(context).colorScheme.primary;
    final inactiveColor = Colors.grey.shade300;

    Widget buildDot(int index) {
      final isDone = index < step;
      final isCurrent = index == step;
      final isActive = index <= step;

      return Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? activeColor : Colors.white,
          border: Border.all(
            color: isActive ? activeColor : inactiveColor,
            width: 2,
          ),
        ),
        child: Center(
          child: isDone
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCurrent ? Colors.white : inactiveColor,
                  ),
                ),
        ),
      );
    }

    Widget buildLine(int index) {
      final isActive = index < step;
      return Expanded(
        child: Container(
          height: 3,
          color: isActive ? activeColor : inactiveColor,
        ),
      );
    }

    Widget buildLabel(String text, int index, TextAlign align) {
      final isActive = index <= step;
      return Expanded(
        child: Text(
          text,
          textAlign: align,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? activeColor : Colors.grey.shade600,
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  buildDot(0),
                  buildLine(0),
                  buildDot(1),
                  buildLine(1),
                  buildDot(2),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                buildLabel('Lost', 0, TextAlign.start),
                buildLabel('Found', 1, TextAlign.center),
                buildLabel('Returned', 2, TextAlign.end),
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
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: Colors.grey.shade600),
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

import 'package:findback/models/item.dart';
import 'package:flutter/material.dart';

class ReportScreen extends StatefulWidget {
  // null = report a new item, otherwise edit this item
  final Item? item;

  const ReportScreen({super.key, this.item});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  static const _statuses = ['Lost', 'Found', 'Returned'];
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  // Same rounded border as the search bar in ItemsScreen
  static const _fieldDecoration = InputDecoration(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  );

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();

  DateTime _date = DateUtils.dateOnly(DateTime.now());
  String _status = 'Lost';

  // Errors only show after the first save attempt
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();

    final item = widget.item;
    if (item != null) {
      // pre-fill the form when editing
      _nameCtrl.text = item.name;
      _descriptionCtrl.text = item.description;
      _locationCtrl.text = item.location;
      _contactCtrl.text = item.contact;
      _date = _parseDate(item.date) ?? _date;
      _status = item.status;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descriptionCtrl.dispose();
    _locationCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  // Items store their date as text, e.g. "5 Dec 2026"
  String _formatDate(DateTime date) {
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  DateTime? _parseDate(String text) {
    final parts = text.split(' ');
    if (parts.length != 3) return null;

    final day = int.tryParse(parts[0]);
    final month = _months.indexOf(parts[1]) + 1;
    final year = int.tryParse(parts[2]);
    if (day == null || month == 0 || year == null) return null;

    return DateTime(year, month, day);
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final earliest = DateTime(2020);

    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      // The range must always include the item's current date
      firstDate: _date.isBefore(earliest) ? _date : earliest,
      lastDate: _date.isAfter(today) ? _date : today,
    );

    if (picked == null || !mounted) return;

    setState(() => _date = picked);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      return;
    }

    final item = Item(
      _nameCtrl.text.trim(),
      _locationCtrl.text.trim(),
      _formatDate(_date),
      _status,
      _contactCtrl.text.trim(),
      _descriptionCtrl.text.trim(),
    );

    Navigator.pop(context, item);
  }

  // Label shown above each field, e.g. "Location *"
  Widget _label(String text, {bool required = false, String note = ''}) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text.rich(
        TextSpan(
          text: text,
          style: const TextStyle(fontWeight: FontWeight.bold),
          children: [
            if (required)
              TextSpan(
                text: ' *',
                style: TextStyle(color: colors.error),
              ),
            if (note.isNotEmpty)
              TextSpan(
                text: ' $note',
                style: TextStyle(
                  fontWeight: FontWeight.normal,
                  color: colors.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Close',
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? 'Edit Report' : 'Report an Item',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  autovalidateMode: _autovalidate,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Item name
                      _label('Item name', required: true),
                      TextFormField(
                        controller: _nameCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: _fieldDecoration,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Item name is required';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Description
                      _label('Description', note: '(optional)'),
                      TextFormField(
                        controller: _descriptionCtrl,
                        minLines: 2,
                        maxLines: 4,
                        decoration: _fieldDecoration,
                      ),
                      const SizedBox(height: 16),

                      // Location
                      _label('Location', required: true),
                      TextFormField(
                        controller: _locationCtrl,
                        textInputAction: TextInputAction.next,
                        decoration: _fieldDecoration,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Location is required';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Date and status
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _label('Date'),
                                InkWell(
                                  onTap: _pickDate,
                                  borderRadius: BorderRadius.circular(12),
                                  child: InputDecorator(
                                    decoration: _fieldDecoration.copyWith(
                                      suffixIcon: const Icon(
                                        Icons.calendar_today_outlined,
                                        size: 20,
                                      ),
                                    ),
                                    child: Text(
                                      _formatDate(_date),
                                      style: const TextStyle(fontSize: 16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _label('Status'),
                                DropdownButtonFormField<String>(
                                  initialValue: _status,
                                  isExpanded: true,
                                  icon: const Icon(Icons.keyboard_arrow_down),
                                  decoration: _fieldDecoration,
                                  items: _statuses.map((status) {
                                    return DropdownMenuItem(
                                      value: status,
                                      child: Text(status),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _status = value);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Contact
                      _label('Contact', required: true),
                      TextFormField(
                        controller: _contactCtrl,
                        textInputAction: TextInputAction.done,
                        decoration: _fieldDecoration,
                        validator: (value) {
                          final text = value?.trim() ?? '';

                          if (text.isEmpty) {
                            return 'Contact is required';
                          }

                          if (text.length < 7) {
                            return 'Contact must be at least 7 characters';
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Save and cancel buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Same colors as the Report Item button in ItemsScreen
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _save,
                    child: Text(_isEditing ? 'Save Changes' : 'Save Report'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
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

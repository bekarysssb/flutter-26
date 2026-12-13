import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_error_text.dart';
import '../../core/api/api_exception.dart';
import '../../core/format/date.dart';
import 'trip.dart';
import 'trip_form_args.dart';
import 'trip_status.dart';
import 'trip_validators.dart';
import 'trips_model.dart';
import 'widgets/memory_photo_card.dart';

/// Create and edit in one screen (R24, R25). Returns the saved trip through
/// Navigator.pop; Back returns null.
class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, required this.args});

  final TripFormArgs args;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers live in State and are disposed (R24).
  final _startText = TextEditingController();
  final _endText = TextEditingController();
  final _budget = TextEditingController();
  final _notes = TextEditingController();

  DateTime? _start;
  DateTime? _end;
  TripStatus _status = TripStatus.planned;
  int? _rating;

  bool _dirty = false;
  bool _saving = false;

  Trip? get _editing => widget.args.trip;

  @override
  void initState() {
    super.initState();
    final trip = _editing;
    if (trip == null) return;
    _start = trip.startDate;
    _end = trip.endDate;
    _startText.text = formatDate(trip.startDate);
    _endText.text = formatDate(trip.endDate);
    _budget.text = trip.budget.toStringAsFixed(0);
    _notes.text = trip.notes ?? '';
    _status = trip.status;
    _rating = trip.rating;
  }

  @override
  void dispose() {
    _startText.dispose();
    _endText.dispose();
    _budget.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickDate({required bool isStart}) async {
    final current = isStart ? _start : (_end ?? _start);
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _start = picked;
        _startText.text = formatDate(picked);
      } else {
        _end = picked;
        _endText.text = formatDate(picked);
      }
      _dirty = true;
    });
  }

  Trip _buildTrip(DateTime start, DateTime end) {
    final notes = _notes.text.trim();
    return Trip(
      id: _editing?.id ?? '',
      countryCode: _editing?.countryCode ?? widget.args.countryCode ?? '',
      countryName: _editing?.countryName ?? widget.args.countryName ?? '',
      startDate: start,
      endDate: end,
      // The validator has already accepted this text as a number.
      budget: double.parse(_budget.text.trim().replaceAll(' ', '')),
      status: _status,
      notes: notes.isEmpty ? null : notes,
      rating: _rating,
    );
  }

  Future<void> _save() async {
    if (_saving) return; // a double tap sends one request (R26)
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final start = _start;
    final end = _end;
    if (start == null || end == null) return;

    final model = context.read<TripsModel>();
    final trip = _buildTrip(start, end);
    setState(() => _saving = true);
    try {
      final saved = trip.isNew
          ? await model.create(trip)
          : await model.update(trip);
      if (!mounted) return;
      // Save pops directly: Navigator.pop is not blocked by PopScope.
      Navigator.of(context).pop(saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(apiErrorText(e))));
    }
  }

  Future<bool> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard your changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final country = _editing?.countryName ?? widget.args.countryName ?? '';
    // R25: a clean form pops freely, a dirty one asks first.
    return PopScope<Trip>(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        // `context` here is build()'s parameter: check that one.
        if (discard && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_editing == null ? 'Plan a trip' : 'Edit trip'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(country, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 16),
                _dateField(isStart: true),
                const SizedBox(height: 12),
                _dateField(isStart: false),
                const SizedBox(height: 12),
                _budgetField(),
                const SizedBox(height: 12),
                _statusField(),
                const SizedBox(height: 12),
                _ratingField(),
                const SizedBox(height: 12),
                _notesField(),
                const SizedBox(height: 24),
                _saveButton(),
                // 1.1.0: a photo to remember, for a saved trip that is done.
                if (_editing case final trip? when _status == TripStatus.done)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: MemoryPhotoCard(trip: trip),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // A readOnly field that opens the date picker (R24).
  Widget _dateField({required bool isStart}) => TextFormField(
    controller: isStart ? _startText : _endText,
    readOnly: true,
    decoration: InputDecoration(
      labelText: isStart ? 'Start date' : 'End date',
      suffixIcon: const Icon(Icons.calendar_today),
    ),
    onTap: () => _pickDate(isStart: isStart),
    // The end-date rule depends on the start: its message appears under
    // the end field, where the problem is.
    validator: (_) => isStart
        ? TripValidators.date(_start)
        : TripValidators.endDate(_start, _end),
  );

  Widget _budgetField() => TextFormField(
    controller: _budget,
    decoration: const InputDecoration(labelText: 'Budget', suffixText: '₸'),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    textInputAction: TextInputAction.next,
    onChanged: (_) => _markDirty(),
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    validator: TripValidators.budget,
  );

  Widget _statusField() => DropdownButtonFormField<TripStatus>(
    initialValue: _status,
    decoration: const InputDecoration(labelText: 'Status'),
    items: [
      for (final s in TripStatus.values)
        DropdownMenuItem(value: s, child: Text(s.label)),
    ],
    onChanged: (value) {
      if (value == null) return;
      setState(() => _status = value); // Done shows the memory photo card
      _markDirty();
    },
  );

  Widget _ratingField() => DropdownButtonFormField<int?>(
    initialValue: _rating,
    decoration: const InputDecoration(labelText: 'Rating'),
    items: [
      const DropdownMenuItem(child: Text('No rating yet')),
      for (var stars = 1; stars <= 5; stars++)
        DropdownMenuItem(value: stars, child: Text('★' * stars)),
    ],
    onChanged: (value) {
      _rating = value;
      _markDirty();
    },
  );

  Widget _notesField() => TextFormField(
    controller: _notes,
    decoration: const InputDecoration(labelText: 'Notes (optional)'),
    maxLines: 3,
    textInputAction: TextInputAction.done,
    onChanged: (_) => _markDirty(),
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    validator: TripValidators.notes,
  );

  // Disabled with a small spinner while the request is in flight (R26).
  Widget _saveButton() => FilledButton(
    onPressed: _saving ? null : _save,
    child: _saving
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Text('Save'),
  );
}

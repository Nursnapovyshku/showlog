import 'package:flutter/material.dart';

import '../models/entry_validators.dart';
import '../models/watch_status.dart';

/// The text controllers of the entry form, created and disposed together
/// by the form's State (R24).
class EntryFormControllers {
  EntryFormControllers({
    required String showName,
    required int? total,
    required int watched,
    required int? rating,
    required String startedOn,
    required String? note,
  }) : showName = TextEditingController(text: showName),
       total = TextEditingController(text: total == null ? '' : '$total'),
       watched = TextEditingController(text: '$watched'),
       rating = TextEditingController(text: rating == null ? '' : '$rating'),
       startedOn = TextEditingController(text: startedOn),
       note = TextEditingController(text: note ?? '');

  final TextEditingController showName;
  final TextEditingController total;
  final TextEditingController watched;
  final TextEditingController rating;
  final TextEditingController startedOn;
  final TextEditingController note;

  static String format(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  void dispose() {
    for (final c in [showName, total, watched, rating, startedOn, note]) {
      c.dispose();
    }
  }
}

/// The fields of the entry form; validators sit beside each field.
class EntryFormFields extends StatelessWidget {
  const EntryFormFields({
    super.key,
    required this.controllers,
    required this.watchedKey,
    required this.status,
    required this.onStatusChanged,
    required this.onTotalChanged,
    required this.onChanged,
    required this.onPickDate,
  });

  final EntryFormControllers controllers;
  final GlobalKey<FormFieldState<String>> watchedKey;
  final WatchStatus status;
  final ValueChanged<WatchStatus> onStatusChanged;
  final VoidCallback onTotalChanged;
  final VoidCallback onChanged;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final c = controllers;
    return Column(
      children: [
        TextFormField(
          controller: c.showName,
          readOnly: true,
          decoration: const InputDecoration(labelText: 'Show'),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<WatchStatus>(
          initialValue: status,
          decoration: const InputDecoration(labelText: 'Status'),
          items: [
            for (final s in WatchStatus.values)
              DropdownMenuItem(value: s, child: Text(s.label)),
          ],
          onChanged: (value) {
            if (value != null) onStatusChanged(value);
          },
        ),
        ..._numbers(context),
        const SizedBox(height: 16),
        TextFormField(
          controller: c.startedOn,
          readOnly: true,
          onTap: onPickDate,
          decoration: const InputDecoration(
            labelText: 'Started on',
            suffixIcon: Icon(Icons.calendar_today),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: c.note,
          maxLines: 3,
          textInputAction: TextInputAction.done,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          onChanged: (_) => onChanged(),
          decoration: const InputDecoration(labelText: 'Note (optional)'),
        ),
      ],
    );
  }

  List<Widget> _numbers(BuildContext context) => [
    const SizedBox(height: 16),
    _number(
      context,
      controller: controllers.total,
      label: 'Total episodes',
      validator: EntryValidators.totalEpisodes,
      onChanged: onTotalChanged,
    ),
    const SizedBox(height: 16),
    _number(
      context,
      fieldKey: watchedKey,
      controller: controllers.watched,
      label: 'Episodes watched',
      // depends on two other fields: the total and the status
      validator: (v) =>
          EntryValidators.episodesWatched(v, controllers.total.text, status),
      onChanged: onChanged,
    ),
    const SizedBox(height: 16),
    _number(
      context,
      controller: controllers.rating,
      label: 'My rating 1–10 (optional)',
      validator: EntryValidators.rating,
      onChanged: onChanged,
    ),
  ];

  /// A number field: digits keyboard, Next moves on, tap outside closes it.
  Widget _number(
    BuildContext context, {
    Key? fieldKey,
    required TextEditingController controller,
    required String label,
    required FormFieldValidator<String> validator,
    required VoidCallback onChanged,
  }) => TextFormField(
    key: fieldKey,
    controller: controller,
    keyboardType: TextInputType.number,
    textInputAction: TextInputAction.next,
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
    validator: validator,
    onChanged: (_) => onChanged(),
    decoration: InputDecoration(labelText: label),
  );
}

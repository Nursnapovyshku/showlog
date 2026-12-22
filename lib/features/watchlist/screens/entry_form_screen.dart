import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_error_text.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../models/entry_form_args.dart';
import '../models/watch_entry.dart';
import '../models/watch_status.dart';
import '../providers/watchlist_notifier.dart';
import 'entry_form_fields.dart';

/// Screen 5: one form for create and edit (R24, R25).
/// Returns the saved [WatchEntry] through Navigator.pop.
class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key, required this.args});

  final EntryFormArgs args;

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _watchedKey = GlobalKey<FormFieldState<String>>();
  late final EntryFormControllers _c;
  late WatchStatus _status;
  late DateTime _startedOn;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    final entry = widget.args.entry;
    _startedOn = entry?.startedOn ?? DateUtils.dateOnly(DateTime.now());
    _status = entry?.status ?? WatchStatus.planToWatch;
    _c = EntryFormControllers(
      showName: widget.args.showName,
      total: entry?.totalEpisodes ?? widget.args.suggestedTotal,
      watched: entry?.episodesWatched ?? 0,
      rating: entry?.rating,
      startedOn: EntryFormControllers.format(_startedOn),
      note: entry?.note,
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  /// Re-checks "Episodes watched" when a field it depends on changes.
  void _revalidateWatched() {
    if (_c.watched.text.isNotEmpty) _watchedKey.currentState?.validate();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startedOn,
      firstDate: DateTime(1990),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return; // Cancel
    setState(() {
      _startedOn = picked;
      _c.startedOn.text = EntryFormControllers.format(picked);
      _dirty = true;
    });
  }

  WatchEntry _buildEntry() {
    final note = _c.note.text.trim();
    return WatchEntry(
      id: widget.args.entry?.id ?? '',
      showId: widget.args.showId,
      showName: widget.args.showName,
      status: _status,
      // Safe: both fields passed their validators just before.
      episodesWatched: int.parse(_c.watched.text.trim()),
      totalEpisodes: int.parse(_c.total.text.trim()),
      rating: int.tryParse(_c.rating.text.trim()),
      startedOn: _startedOn,
      note: note.isEmpty ? null : note,
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final watchlist = context.read<WatchlistNotifier>();
    try {
      final saved = await watchlist.save(_buildEntry(), show: widget.args.show);
      if (!mounted || saved == null) return;
      // Navigator.pop is not blocked by PopScope: Save never asks.
      Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(ApiErrorText.of(e))));
    }
  }

  Future<void> _confirmLeave() async {
    final leave = await ConfirmDialog.show(
      context,
      title: 'Discard changes?',
      message: 'You have unsaved changes in this form.',
      confirmLabel: 'Discard',
    );
    if (leave && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<WatchlistNotifier>().isSaving;
    return PopScope(
      canPop: !_dirty, // a clean form leaves without asking
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmLeave());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.args.isEdit ? 'Edit entry' : 'Add to watchlist'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              EntryFormFields(
                controllers: _c,
                watchedKey: _watchedKey,
                status: _status,
                onStatusChanged: (value) {
                  setState(() => _status = value);
                  _markDirty();
                  _revalidateWatched();
                },
                onTotalChanged: () {
                  _markDirty();
                  _revalidateWatched();
                },
                onChanged: _markDirty,
                onPickDate: _pickDate,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: saving ? null : _save,
                child: saving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

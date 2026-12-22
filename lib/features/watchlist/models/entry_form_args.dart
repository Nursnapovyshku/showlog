import '../../catalogue/models/show.dart';
import 'watch_entry.dart';

/// What the entry form needs: a new entry for [show], or an existing [entry].
class EntryFormArgs {
  const EntryFormArgs.create({required Show this.show, this.suggestedTotal})
    : entry = null;

  const EntryFormArgs.edit({required WatchEntry this.entry, this.show})
    : suggestedTotal = null;

  final WatchEntry? entry;
  final Show? show;

  /// Sum of the season episode counts from TVmaze, to prefill the form.
  final int? suggestedTotal;

  bool get isEdit => entry != null;

  int get showId => entry?.showId ?? show?.id ?? 0;
  String get showName => entry?.showName ?? show?.name ?? '';
}

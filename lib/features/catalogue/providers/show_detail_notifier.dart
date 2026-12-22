import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../models/show_details.dart';
import '../repositories/catalogue_repository.dart';

/// The seasons of one show. Lives only as long as the detail screen.
class ShowDetailNotifier extends ChangeNotifier {
  ShowDetailNotifier(this._repository, this.showId);

  final CatalogueRepository _repository;
  final int showId;

  ShowDetails? details;
  bool isLoading = false;
  ApiException? error;
  bool _disposed = false;

  Future<void> load() async {
    isLoading = true;
    error = null;
    _notify();
    try {
      details = await _repository.getDetails(showId);
    } on ApiException catch (e) {
      error = e;
    }
    isLoading = false;
    _notify();
  }

  /// R12: when the user pops the screen mid-request the answer still
  /// arrives, but this line keeps it from touching a disposed notifier —
  /// the console stays clean.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

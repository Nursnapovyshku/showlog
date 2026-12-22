import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/catalogue_notifier.dart';
import 'catalogue_body.dart';

/// Screen 2: all TVmaze shows page by page, or search-as-you-type.
class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    final catalogue = context.read<CatalogueNotifier>();
    _search.text = catalogue.query;
    // After the first frame: notifying during build is not allowed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!catalogue.hasLoaded) unawaited(catalogue.search(''));
    });
  }

  /// Near the end of the list → ask for the next page (F4).
  void _onScroll() {
    if (_scroll.position.extentAfter < 800) {
      unawaited(context.read<CatalogueNotifier>().loadMore());
    }
  }

  void _clear() {
    _search.clear();
    unawaited(context.read<CatalogueNotifier>().search(''));
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shows')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              // read inside the callback, not in build (R18)
              onChanged: (text) =>
                  context.read<CatalogueNotifier>().onQueryChanged(text),
              onSubmitted: (text) =>
                  unawaited(context.read<CatalogueNotifier>().search(text)),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              decoration: InputDecoration(
                hintText: 'Search TV shows',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Clear',
                  icon: const Icon(Icons.clear),
                  onPressed: _clear,
                ),
              ),
            ),
          ),
          Expanded(
            child: CatalogueBody(onClearSearch: _clear, controller: _scroll),
          ),
        ],
      ),
    );
  }
}

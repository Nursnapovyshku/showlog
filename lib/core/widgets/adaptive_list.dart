import 'package:flutter/material.dart';

/// State 4 of 4: data. One column on a phone, a two-column grid from
/// 600 px, decided by LayoutBuilder (R27, F6). Rows grow with the text, so
/// the largest system font never overflows (no fixed tile height).
class AdaptiveList extends StatelessWidget {
  const AdaptiveList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.footer,
    this.controller,
  });

  static const double breakpoint = 600;

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;

  /// Shown after the last row, e.g. "loading the next page".
  final Widget? footer;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= breakpoint ? 2 : 1;
        final rows = (itemCount / columns).ceil();
        final extra = footer == null ? 0 : 1;
        return ListView.builder(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(8),
          itemCount: rows + extra,
          itemBuilder: (context, row) {
            if (row == rows) return footer ?? const SizedBox.shrink();
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var col = 0; col < columns; col++)
                  Expanded(
                    child: row * columns + col < itemCount
                        ? itemBuilder(context, row * columns + col)
                        : const SizedBox.shrink(),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

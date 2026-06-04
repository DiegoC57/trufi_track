import 'package:flutter/material.dart';

class LineasSectionTitle extends StatelessWidget {
  final String title;
  final int? resultCount;
  final bool isSearching;
  final VoidCallback onClearSearch;

  const LineasSectionTitle({
    super.key,
    required this.title,
    required this.isSearching,
    required this.onClearSearch,
    this.resultCount,
  });

  @override
  Widget build(BuildContext context) {
    final text = isSearching && resultCount != null
        ? '$title ($resultCount)'
        : title;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Row(
        children: [
          Text(
            text,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Spacer(),
          if (isSearching)
            TextButton(
              onPressed: onClearSearch,
              child: const Text('Ver todas'),
            ),
        ],
      ),
    );
  }
}
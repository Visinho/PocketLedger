import 'package:flutter/material.dart';

class CategoryBars extends StatelessWidget {
  const CategoryBars({super.key, required this.values});

  final Map<String, double> values;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return const Center(child: Text('No expenses recorded this month.'));
    }
    final List<MapEntry<String, double>> sorted = values.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final double maximum = sorted.first.value;

    return Column(
      children: sorted.take(5).map((entry) {
        final double ratio = maximum == 0 ? 0 : entry.value / maximum;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: Text(entry.key)),
                  Text('\$${entry.value.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 9,
                  value: ratio,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

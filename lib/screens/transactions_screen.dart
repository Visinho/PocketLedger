import 'package:flutter/material.dart';

import '../models/ledger_transaction.dart';
import '../services/ledger_controller.dart';
import '../widgets/transaction_tile.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({
    super.key,
    required this.controller,
    required this.onEdit,
  });

  final LedgerController controller;
  final ValueChanged<LedgerTransaction> onEdit;

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _query = '';
  TransactionType? _filter;

  @override
  Widget build(BuildContext context) {
    final List<LedgerTransaction> filtered = widget.controller.transactions.where((item) {
      final bool matchesQuery = item.title.toLowerCase().contains(_query.toLowerCase()) ||
          item.category.toLowerCase().contains(_query.toLowerCase());
      final bool matchesType = _filter == null || item.type == _filter;
      return matchesQuery && matchesType;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        Text('Transactions', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Text('Search, review, edit, or remove your records.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            SizedBox(
              width: 360,
              child: TextField(
                onChanged: (String value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  hintText: 'Search title or category',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            FilterChip(
              label: const Text('All'),
              selected: _filter == null,
              onSelected: (_) => setState(() => _filter = null),
            ),
            FilterChip(
              label: const Text('Income'),
              selected: _filter == TransactionType.income,
              onSelected: (_) => setState(() => _filter = TransactionType.income),
            ),
            FilterChip(
              label: const Text('Expenses'),
              selected: _filter == TransactionType.expense,
              onSelected: (_) => setState(() => _filter = TransactionType.expense),
            ),
          ],
        ),
        const SizedBox(height: 22),
        if (filtered.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 70, horizontal: 24),
              child: Column(children: <Widget>[
                Icon(widget.controller.transactions.isEmpty ? Icons.receipt_long_outlined : Icons.search_off_rounded, size: 52, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 14),
                Text(widget.controller.transactions.isEmpty ? 'Your ledger is empty' : 'No matching transactions found.', style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(widget.controller.transactions.isEmpty ? 'Use Add transaction to record your first income or expense.' : 'Try changing the search text or selected filter.'),
              ]),
            ),
          )
        else
          ...filtered.map((item) => TransactionTile(
                transaction: item,
                onEdit: () => widget.onEdit(item),
                onDelete: () => widget.controller.deleteTransaction(item.id),
                currencySymbol: widget.controller.currencySymbol,
              )),
      ],
    );
  }
}

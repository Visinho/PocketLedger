import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/ledger_transaction.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.onEdit,
    required this.onDelete,
    required this.currencySymbol,
  });

  final LedgerTransaction transaction;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String currencySymbol;

  IconData get _icon {
    switch (transaction.category) {
      case 'Food':
        return Icons.restaurant_rounded;
      case 'Transport':
        return Icons.directions_transit_rounded;
      case 'Bills':
        return Icons.receipt_long_rounded;
      case 'Shopping':
        return Icons.shopping_bag_rounded;
      case 'Health':
        return Icons.favorite_rounded;
      case 'Salary':
        return Icons.work_rounded;
      case 'Freelance':
        return Icons.laptop_mac_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isIncome = transaction.type == TransactionType.income;
    final Color accent = isIncome ? const Color(0xFF139A74) : const Color(0xFFE35D6A);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(_icon, color: accent),
        ),
        title: Text(transaction.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
          '${transaction.category} • ${DateFormat('MMM d, y').format(transaction.date)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              '${isIncome ? '+' : '-'}$currencySymbol${transaction.amount.toStringAsFixed(2)}',
              style: TextStyle(fontWeight: FontWeight.w800, color: accent),
            ),
            PopupMenuButton<String>(
              tooltip: 'Transaction actions',
              onSelected: (String value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (BuildContext context) => const <PopupMenuEntry<String>>[
                PopupMenuItem<String>(value: 'edit', child: Text('Edit')),
                PopupMenuItem<String>(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

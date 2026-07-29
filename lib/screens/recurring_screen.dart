import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/ledger_transaction.dart';
import '../models/recurring_transaction.dart';
import '../services/ledger_controller.dart';

class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key, required this.controller});
  final LedgerController controller;

  Future<void> _open(BuildContext context, [RecurringTransaction? existing]) async {
    final RecurringTransaction? result = await showDialog<RecurringTransaction>(
      context: context,
      builder: (_) => _RecurringDialog(existing: existing, symbol: controller.currencySymbol),
    );
    if (result != null) await controller.saveRecurring(result);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(24), children: <Widget>[
      Row(children: <Widget>[
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text('Recurring', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text('Automate regular income, bills, and subscriptions.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ])),
        FilledButton.icon(onPressed: () => _open(context), icon: const Icon(Icons.add_rounded), label: const Text('New recurring')),
      ]),
      const SizedBox(height: 22),
      Card(child: Padding(padding: const EdgeInsets.all(20), child: Row(children: <Widget>[
        Icon(Icons.autorenew_rounded, size: 36, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 16),
        Expanded(child: Text('Due items are generated automatically whenever PocketLedger opens.', style: Theme.of(context).textTheme.bodyLarge)),
      ]))),
      const SizedBox(height: 18),
      if (controller.recurring.isEmpty)
        Card(child: Padding(padding: const EdgeInsets.symmetric(vertical: 70, horizontal: 24), child: Column(children: <Widget>[
          Icon(Icons.event_repeat_outlined, size: 56, color: Theme.of(context).colorScheme.primary), const SizedBox(height: 14),
          const Text('No recurring transactions', style: TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 6),
          const Text('Add salary, rent, subscriptions, or other regular payments.'),
        ]))),
      ...controller.recurring.map((item) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Card(child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        leading: CircleAvatar(backgroundColor: item.type == TransactionType.income ? const Color(0xFF139A74).withValues(alpha: .14) : const Color(0xFFE35D6A).withValues(alpha: .14), child: Icon(item.type == TransactionType.income ? Icons.south_west_rounded : Icons.north_east_rounded, color: item.type == TransactionType.income ? const Color(0xFF139A74) : const Color(0xFFE35D6A))),
        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('${item.frequency.name} • Next: ${DateFormat.yMMMd().format(item.nextDueDate)}'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Text(controller.money(item.amount), style: const TextStyle(fontWeight: FontWeight.w900)),
          Switch(value: item.enabled, onChanged: (value) => controller.toggleRecurring(item.id, value)),
          PopupMenuButton<String>(onSelected: (value) { if (value == 'edit') _open(context, item); if (value == 'delete') controller.deleteRecurring(item.id); }, itemBuilder: (_) => const <PopupMenuEntry<String>>[PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Delete'))]),
        ]),
      )))),
    ]);
  }
}

class _RecurringDialog extends StatefulWidget {
  const _RecurringDialog({this.existing, required this.symbol});
  final RecurringTransaction? existing;
  final String symbol;
  @override State<_RecurringDialog> createState() => _RecurringDialogState();
}

class _RecurringDialogState extends State<_RecurringDialog> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController title;
  late final TextEditingController amount;
  late TransactionType type;
  late String category;
  late RecurrenceFrequency frequency;
  late DateTime nextDue;

  List<String> get categories => type == TransactionType.expense
      ? const ['Food','Transport','Bills','Shopping','Health','Education','Other']
      : const ['Salary','Freelance','Gift','Investment','Other'];

  @override void initState() { super.initState(); final item = widget.existing; title = TextEditingController(text: item?.title ?? ''); amount = TextEditingController(text: item == null ? '' : item.amount.toStringAsFixed(2)); type = item?.type ?? TransactionType.expense; category = item?.category ?? 'Bills'; frequency = item?.frequency ?? RecurrenceFrequency.monthly; nextDue = item?.nextDueDate ?? DateTime.now(); }
  @override void dispose() { title.dispose(); amount.dispose(); super.dispose(); }

  @override Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.existing == null ? 'New recurring transaction' : 'Edit recurring transaction'),
    content: SizedBox(width: 460, child: Form(key: _key, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      SegmentedButton<TransactionType>(segments: const [ButtonSegment(value: TransactionType.expense, label: Text('Expense')), ButtonSegment(value: TransactionType.income, label: Text('Income'))], selected: <TransactionType>{type}, onSelectionChanged: (values) => setState(() { type = values.first; if (!categories.contains(category)) category = categories.first; })),
      const SizedBox(height: 14),
      TextFormField(controller: title, decoration: const InputDecoration(labelText: 'Title'), validator: (value) => value == null || value.trim().isEmpty ? 'Enter a title.' : null), const SizedBox(height: 12),
      TextFormField(controller: amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Amount', prefixText: '${widget.symbol} '), validator: (value) { final number = double.tryParse(value ?? ''); return number == null || number <= 0 ? 'Enter a valid amount.' : null; }), const SizedBox(height: 12),
      DropdownButtonFormField<String>(key: ValueKey(type), initialValue: category, decoration: const InputDecoration(labelText: 'Category'), items: categories.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(), onChanged: (value) => category = value ?? categories.first), const SizedBox(height: 12),
      DropdownButtonFormField<RecurrenceFrequency>(initialValue: frequency, decoration: const InputDecoration(labelText: 'Frequency'), items: RecurrenceFrequency.values.map((item) => DropdownMenuItem(value: item, child: Text(item.name))).toList(), onChanged: (value) => frequency = value ?? RecurrenceFrequency.monthly), const SizedBox(height: 12),
      ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.calendar_month_rounded), title: const Text('Next due date'), subtitle: Text(DateFormat.yMMMd().format(nextDue)), onTap: () async { final selected = await showDatePicker(context: context, initialDate: nextDue, firstDate: DateTime.now().subtract(const Duration(days: 1)), lastDate: DateTime.now().add(const Duration(days: 3650))); if (selected != null) setState(() => nextDue = selected); }),
    ])))),
    actions: <Widget>[TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), FilledButton(onPressed: () { if (!_key.currentState!.validate()) return; Navigator.pop(context, RecurringTransaction(id: widget.existing?.id ?? '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(9999)}', title: title.text.trim(), amount: double.parse(amount.text), category: category, type: type, frequency: frequency, nextDueDate: nextDue, enabled: widget.existing?.enabled ?? true)); }, child: const Text('Save'))],
  );
}

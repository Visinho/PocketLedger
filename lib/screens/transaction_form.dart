import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/ledger_transaction.dart';
import '../services/ledger_controller.dart';

class TransactionForm extends StatefulWidget {
  const TransactionForm({super.key, this.existing, required this.controller});

  final LedgerTransaction? existing;
  final LedgerController controller;

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  late String _category;
  late DateTime _date;

  static const List<String> _expenseCategories = <String>[
    'Food', 'Transport', 'Bills', 'Shopping', 'Health', 'Education', 'Other'
  ];
  static const List<String> _incomeCategories = <String>[
    'Salary', 'Freelance', 'Gift', 'Investment', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    final LedgerTransaction? item = widget.existing;
    _titleController = TextEditingController(text: item?.title ?? '');
    _amountController = TextEditingController(
      text: item == null ? '' : item.amount.toStringAsFixed(2),
    );
    _noteController = TextEditingController(text: item?.note ?? '');
    _type = item?.type ?? TransactionType.expense;
    _category = item?.category ?? 'Food';
    _date = item?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<String> get _categories => _type == TransactionType.expense
      ? _expenseCategories
      : _incomeCategories;

  void _changeType(TransactionType type) {
    setState(() {
      _type = type;
      if (!_categories.contains(_category)) _category = _categories.first;
    });
  }

  Future<void> _selectDate() async {
    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selected != null) setState(() => _date = selected);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final double amount = double.parse(_amountController.text.trim());
    Navigator.of(context).pop(
      LedgerTransaction(
        id: widget.existing?.id ??
            '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(99999)}',
        title: _titleController.text.trim(),
        amount: amount,
        category: _category,
        date: _date,
        type: _type,
        note: _noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          18,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(widget.existing == null ? 'New transaction' : 'Edit transaction',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      )),
              const SizedBox(height: 20),
              SegmentedButton<TransactionType>(
                segments: const <ButtonSegment<TransactionType>>[
                  ButtonSegment<TransactionType>(
                    value: TransactionType.expense,
                    icon: Icon(Icons.arrow_upward_rounded),
                    label: Text('Expense'),
                  ),
                  ButtonSegment<TransactionType>(
                    value: TransactionType.income,
                    icon: Icon(Icons.arrow_downward_rounded),
                    label: Text('Income'),
                  ),
                ],
                selected: <TransactionType>{_type},
                onSelectionChanged: (Set<TransactionType> value) =>
                    _changeType(value.first),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  prefixIcon: Icon(Icons.edit_rounded),
                ),
                validator: (String? value) => value == null || value.trim().isEmpty
                    ? 'Enter a transaction title.'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Amount',
                  prefixText: '${widget.controller.currencySymbol} ',
                  prefixIcon: const Icon(Icons.payments_rounded),
                ),
                validator: (String? value) {
                  final double? amount = double.tryParse(value?.trim() ?? '');
                  if (amount == null || amount <= 0) return 'Enter a valid amount.';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_rounded),
                ),
                items: _categories
                    .map((String item) =>
                        DropdownMenuItem<String>(value: item, child: Text(item)))
                    .toList(),
                onChanged: (String? value) =>
                    setState(() => _category = value ?? _category),
              ),
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_month_rounded),
                  ),
                  child: Text(DateFormat('EEEE, MMM d, y').format(_date)),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _noteController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.check_rounded),
                label: Text(widget.existing == null
                    ? 'Save transaction'
                    : 'Update transaction'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

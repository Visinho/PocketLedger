import 'dart:math';
import 'package:flutter/material.dart';
import '../models/savings_goal.dart';
import '../services/ledger_controller.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key, required this.controller});
  final LedgerController controller;

  IconData _icon(String category) => <String, IconData>{
    'Emergency': Icons.health_and_safety_rounded,
    'Technology': Icons.laptop_mac_rounded,
    'Travel': Icons.flight_takeoff_rounded,
    'Vehicle': Icons.directions_car_rounded,
    'Education': Icons.school_rounded,
  }[category] ?? Icons.savings_rounded;

  Future<void> _openForm(BuildContext context, [SavingsGoal? existing]) async {
    final SavingsGoal? result = await showDialog<SavingsGoal>(context: context, builder: (_) => _GoalDialog(existing: existing, symbol: controller.currencySymbol));
    if (result != null) await controller.saveGoal(result);
  }

  Future<void> _contribute(BuildContext context, SavingsGoal goal) async {
    final TextEditingController input = TextEditingController();
    final double? value = await showDialog<double>(context: context, builder: (dialogContext) => AlertDialog(
      title: Text('Add to ${goal.title}'),
      content: TextField(controller: input, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(prefixText: '${controller.currencySymbol} ', labelText: 'Contribution')),
      actions: <Widget>[TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(dialogContext, double.tryParse(input.text.trim())), child: const Text('Add'))],
    ));
    if (value != null && value > 0) await controller.contributeToGoal(goal.id, value);
  }

  @override
  Widget build(BuildContext context) {
    final double saved = controller.goals.fold<double>(0, (sum, goal) => sum + goal.savedAmount);
    final double targets = controller.goals.fold<double>(0, (sum, goal) => sum + goal.targetAmount);
    return ListView(padding: const EdgeInsets.all(24), children: <Widget>[
      Row(children: <Widget>[
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text('Savings goals', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text('Turn future plans into measurable progress.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ])),
        FilledButton.icon(onPressed: () => _openForm(context), icon: const Icon(Icons.add_rounded), label: const Text('New goal')),
      ]),
      const SizedBox(height: 22),
      Card(child: Padding(padding: const EdgeInsets.all(22), child: Row(children: <Widget>[
        Icon(Icons.flag_rounded, color: Theme.of(context).colorScheme.primary, size: 34), const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[Text('${controller.goals.length} active goals', style: const TextStyle(fontWeight: FontWeight.w800)), Text('${controller.money(saved)} saved toward ${controller.money(targets)}')]))
      ]))),
      const SizedBox(height: 18),
      if (controller.goals.isEmpty)
        Card(child: Padding(padding: const EdgeInsets.symmetric(vertical: 70, horizontal: 24), child: Column(children: <Widget>[Icon(Icons.savings_outlined, size: 56, color: Theme.of(context).colorScheme.primary), const SizedBox(height: 14), const Text('No savings goals yet', style: TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 6), const Text('Create a goal for an emergency fund, laptop, holiday, or another priority.')]))),
      ...controller.goals.map((goal) => Padding(padding: const EdgeInsets.only(bottom: 14), child: Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(children: <Widget>[
        Row(children: <Widget>[
          CircleAvatar(backgroundColor: Theme.of(context).colorScheme.primaryContainer, child: Icon(_icon(goal.category), color: Theme.of(context).colorScheme.primary)),
          const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[Text(goal.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)), Text(goal.isComplete ? 'Goal completed' : goal.category)])),
          PopupMenuButton<String>(onSelected: (value) { if (value == 'edit') _openForm(context, goal); if (value == 'delete') controller.deleteGoal(goal.id); }, itemBuilder: (_) => const <PopupMenuEntry<String>>[PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Delete'))]),
        ]),
        const SizedBox(height: 18), LinearProgressIndicator(value: goal.progress, minHeight: 10, borderRadius: BorderRadius.circular(99)), const SizedBox(height: 10),
        Row(children: <Widget>[Expanded(child: Text('${controller.money(goal.savedAmount)} of ${controller.money(goal.targetAmount)}')), Text('${(goal.progress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w900))]),
        const SizedBox(height: 14), Align(alignment: Alignment.centerRight, child: FilledButton.tonalIcon(onPressed: goal.isComplete ? null : () => _contribute(context, goal), icon: const Icon(Icons.add_rounded), label: const Text('Contribute'))),
      ]))))),
    ]);
  }
}

class _GoalDialog extends StatefulWidget {
  const _GoalDialog({this.existing, required this.symbol});
  final SavingsGoal? existing;
  final String symbol;
  @override State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController title;
  late final TextEditingController target;
  late final TextEditingController saved;
  late String category;
  @override void initState() { super.initState(); final item = widget.existing; title = TextEditingController(text: item?.title ?? ''); target = TextEditingController(text: item == null ? '' : item.targetAmount.toStringAsFixed(2)); saved = TextEditingController(text: item == null ? '0' : item.savedAmount.toStringAsFixed(2)); category = item?.category ?? 'General'; }
  @override void dispose() { title.dispose(); target.dispose(); saved.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.existing == null ? 'Create savings goal' : 'Edit savings goal'),
    content: SizedBox(width: 440, child: Form(key: _key, child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      TextFormField(controller: title, decoration: const InputDecoration(labelText: 'Goal name'), validator: (value) => value == null || value.trim().isEmpty ? 'Enter a goal name.' : null), const SizedBox(height: 12),
      TextFormField(controller: target, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Target amount', prefixText: '${widget.symbol} '), validator: (value) { final amount = double.tryParse(value ?? ''); return amount == null || amount <= 0 ? 'Enter a valid target.' : null; }), const SizedBox(height: 12),
      TextFormField(controller: saved, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Already saved', prefixText: '${widget.symbol} ')), const SizedBox(height: 12),
      DropdownButtonFormField<String>(initialValue: category, decoration: const InputDecoration(labelText: 'Category'), items: const ['General','Emergency','Technology','Travel','Vehicle','Education'].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(), onChanged: (value) => category = value ?? 'General'),
    ]))),
    actions: <Widget>[TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), FilledButton(onPressed: () { if (!_key.currentState!.validate()) return; Navigator.pop(context, SavingsGoal(id: widget.existing?.id ?? '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(9999)}', title: title.text.trim(), targetAmount: double.parse(target.text), savedAmount: double.tryParse(saved.text) ?? 0, category: category, createdAt: widget.existing?.createdAt ?? DateTime.now())); }, child: const Text('Save goal'))],
  );
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/ledger_controller.dart';
import '../widgets/brand_mark.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});
  final LedgerController controller;

  Future<void> _editBudget(BuildContext context) async {
    final TextEditingController input = TextEditingController(text: controller.monthlyBudget.toStringAsFixed(0));
    final double? value = await showDialog<double>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Monthly budget'),
      content: TextField(controller: input, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(prefixText: '${controller.currencySymbol} ', labelText: 'Budget amount')),
      actions: <Widget>[TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(dialogContext, double.tryParse(input.text.trim())), child: const Text('Save'))],
    ));
    if (value != null && value > 0) await controller.setBudget(value);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(24), children: <Widget>[
      Text('Settings', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: 22),
      Card(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: <Widget>[
        const BrandMark(size: 58), const SizedBox(height: 12),
        Text('Simple money clarity, wherever you are.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]))),
      const SizedBox(height: 16),
      Card(child: Column(children: <Widget>[
        SwitchListTile(secondary: const Icon(Icons.dark_mode_rounded), title: const Text('Dark mode'), subtitle: const Text('Use a darker theme throughout the app.'), value: controller.darkMode, onChanged: controller.setDarkMode),
        const Divider(height: 1),
        ListTile(leading: const Icon(Icons.savings_rounded), title: const Text('Monthly budget'), subtitle: Text(controller.money(controller.monthlyBudget)), trailing: const Icon(Icons.chevron_right_rounded), onTap: () => _editBudget(context)),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.currency_exchange_rounded),
          title: const Text('Currency'),
          subtitle: Text('${controller.currencyCode} (${controller.currencySymbol})'),
          trailing: DropdownButton<String>(value: controller.currencyCode, underline: const SizedBox.shrink(), items: const <String>['USD','EUR','GBP','NGN'].map((code) => DropdownMenuItem(value: code, child: Text(code))).toList(), onChanged: (value) { if (value != null) controller.setCurrency(value); }),
        ),
      ])),
      const SizedBox(height: 16),
      Card(child: Column(children: <Widget>[
        ListTile(leading: const Icon(Icons.auto_awesome_rounded), title: const Text('Load presentation data'), subtitle: const Text('Add realistic transactions, goals, and recurring templates when the app is empty.'), onTap: () async { await controller.loadSampleData(); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Presentation data is ready.'))); }),
        const Divider(height: 1),
        ListTile(leading: const Icon(Icons.file_download_outlined), title: const Text('Export transactions'), subtitle: const Text('Copy all records as CSV for Excel or Google Sheets.'), onTap: () async { await Clipboard.setData(ClipboardData(text: controller.exportCsv())); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV copied to the clipboard.'))); }),
        const Divider(height: 1),
        ListTile(leading: Icon(Icons.delete_forever_rounded, color: Theme.of(context).colorScheme.error), title: Text('Clear all data', style: TextStyle(color: Theme.of(context).colorScheme.error)), subtitle: const Text('Permanently remove transactions, goals, and recurring templates.'), onTap: () async {
          final bool? confirmed = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(title: const Text('Clear all PocketLedger data?'), content: const Text('Transactions, savings goals, and recurring templates will be removed. This cannot be undone.'), actions: <Widget>[TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Clear data'))]));
          if (confirmed == true) await controller.clearAll();
        }),
      ])),
      const SizedBox(height: 22),
      Center(child: Text('PocketLedger Pro 2.0 • Offline-first • Web & Android', style: Theme.of(context).textTheme.bodySmall)),
    ]);
  }
}

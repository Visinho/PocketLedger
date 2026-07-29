import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/ledger_transaction.dart';
import '../services/ledger_controller.dart';
import '../widgets/category_bars.dart';
import '../widgets/category_donut.dart';
import '../widgets/metric_card.dart';
import '../widgets/transaction_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.controller, required this.onEdit, required this.onAdd});
  final LedgerController controller;
  final ValueChanged<LedgerTransaction> onEdit;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final double income = controller.incomeForMonth(now);
    final double expenses = controller.expenseForMonth(now);
    final double budgetLeft = controller.monthlyBudget - expenses;
    final double budgetRatio = controller.monthlyBudget <= 0 ? 0 : expenses / controller.monthlyBudget;
    final List<LedgerTransaction> recent = controller.transactionsForMonth(now).take(5).toList();
    final List<LedgerTransaction> monthItems = controller.transactionsForMonth(now);
    final LedgerTransaction? largest = controller.largestExpenseForMonth(now);
    final Map<String, double> categories = controller.expensesByCategory(now);
    final DateTime previousMonth = DateTime(now.year, now.month - 1);
    final double previousSpent = controller.expenseForMonth(previousMonth);
    final double change = previousSpent == 0 ? 0 : ((expenses - previousSpent) / previousSpent) * 100;

    String health;
    Color healthColor;
    if (budgetRatio > 1) { health = 'Budget exceeded'; healthColor = Theme.of(context).colorScheme.error; }
    else if (budgetRatio >= .9) { health = 'Near limit'; healthColor = const Color(0xFFE35D6A); }
    else if (budgetRatio >= .7) { health = 'Watch spending'; healthColor = const Color(0xFFF0A43C); }
    else { health = 'Healthy'; healthColor = const Color(0xFF139A74); }

    return LayoutBuilder(builder: (context, constraints) {
      final bool wide = constraints.maxWidth >= 900;
      return ListView(padding: EdgeInsets.all(wide ? 32 : 18), children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: <Widget>[
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text('Financial overview', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1.1)),
            const SizedBox(height: 5),
            Text(DateFormat('MMMM y').format(now), style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ])),
          if (wide) FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add_rounded), label: const Text('Add transaction')),
        ]),
        const SizedBox(height: 22),
        GridView.count(crossAxisCount: wide ? 4 : 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: wide ? 1.6 : 1.05, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: <Widget>[
          MetricCard(label: 'Balance', value: controller.money(controller.totalBalance), icon: Icons.account_balance_wallet_rounded, tint: Theme.of(context).colorScheme.primary, caption: 'Across all records'),
          MetricCard(label: 'Income', value: controller.money(income), icon: Icons.south_west_rounded, tint: const Color(0xFF139A74), caption: 'This month'),
          MetricCard(label: 'Expenses', value: controller.money(expenses), icon: Icons.north_east_rounded, tint: const Color(0xFFE35D6A), caption: 'This month'),
          MetricCard(label: 'Budget left', value: controller.money(budgetLeft), icon: Icons.savings_rounded, tint: healthColor, caption: health),
        ]),
        const SizedBox(height: 18),
        GridView.count(crossAxisCount: wide ? 3 : 1, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: wide ? 2.4 : 3.0, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: <Widget>[
          _InsightCard(icon: Icons.receipt_long_rounded, label: 'Transactions this month', value: '${monthItems.length}'),
          _InsightCard(icon: Icons.calendar_today_rounded, label: 'Average daily spending', value: controller.money(controller.averageDailySpend(now))),
          _InsightCard(icon: Icons.trending_up_rounded, label: 'Largest expense', value: largest == null ? controller.money(0) : controller.money(largest.amount), caption: largest?.title),
        ]),
        const SizedBox(height: 18),
        if (wide)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Expanded(flex: 3, child: _Recent(items: recent, controller: controller, onEdit: onEdit)),
            const SizedBox(width: 18),
            Expanded(flex: 2, child: _Spending(controller: controller, categories: categories, expenses: expenses, budgetRatio: budgetRatio, health: health, healthColor: healthColor, change: change, previousSpent: previousSpent)),
          ])
        else ...<Widget>[
          _Spending(controller: controller, categories: categories, expenses: expenses, budgetRatio: budgetRatio, health: health, healthColor: healthColor, change: change, previousSpent: previousSpent),
          const SizedBox(height: 18),
          _Recent(items: recent, controller: controller, onEdit: onEdit),
        ],
      ]);
    });
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.icon, required this.label, required this.value, this.caption});
  final IconData icon; final String label; final String value; final String? caption;
  @override Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(18), child: Row(children: <Widget>[
    CircleAvatar(backgroundColor: Theme.of(context).colorScheme.primaryContainer, child: Icon(icon, color: Theme.of(context).colorScheme.primary)), const SizedBox(width: 14),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[Text(label, style: Theme.of(context).textTheme.bodySmall), Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)), if (caption != null) Text(caption!, maxLines: 1, overflow: TextOverflow.ellipsis)])),
  ])));
}

class _Spending extends StatelessWidget {
  const _Spending({required this.controller, required this.categories, required this.expenses, required this.budgetRatio, required this.health, required this.healthColor, required this.change, required this.previousSpent});
  final LedgerController controller; final Map<String,double> categories; final double expenses; final double budgetRatio; final String health; final Color healthColor; final double change; final double previousSpent;
  @override Widget build(BuildContext context) {
    final entries = categories.entries.toList()..sort((a,b) => b.value.compareTo(a.value));
    final String top = entries.isEmpty ? 'No category data yet' : '${entries.first.key} is your top category';
    return Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Text('Monthly spending', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)), const SizedBox(height: 5),
      Text('Category breakdown and budget usage', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)), const SizedBox(height: 18),
      Center(child: CategoryDonut(values: categories, centerLabel: controller.money(expenses, decimalDigits: 0))), const SizedBox(height: 18),
      Row(children: <Widget>[Expanded(child: Text(controller.money(expenses), style: const TextStyle(fontWeight: FontWeight.w800))), Text('${(budgetRatio * 100).round()}%')]), const SizedBox(height: 8),
      LinearProgressIndicator(value: budgetRatio.clamp(0.0, 1.0).toDouble(), minHeight: 10, color: healthColor, borderRadius: BorderRadius.circular(99)), const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
        Chip(avatar: Icon(Icons.favorite_rounded, size: 18, color: healthColor), label: Text(health)),
        Chip(avatar: Icon(change <= 0 ? Icons.trending_down_rounded : Icons.trending_up_rounded, size: 18), label: Text(previousSpent == 0 ? 'No prior-month data' : '${change.abs().round()}% ${change <= 0 ? 'less' : 'more'} than last month')),
        Chip(avatar: const Icon(Icons.star_rounded, size: 18), label: Text(top)),
      ]), const SizedBox(height: 16), CategoryBars(values: categories),
    ])));
  }
}

class _Recent extends StatelessWidget {
  const _Recent({required this.items, required this.controller, required this.onEdit});
  final List<LedgerTransaction> items; final LedgerController controller; final ValueChanged<LedgerTransaction> onEdit;
  @override Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
    Text('Recent transactions', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)), const SizedBox(height: 18),
    if (items.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 36), child: Center(child: Column(children: <Widget>[Icon(Icons.receipt_long_outlined, size: 46, color: Theme.of(context).colorScheme.primary), const SizedBox(height: 12), const Text('No transactions yet', style: TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 5), const Text('Add your first income or expense to begin.')]))),
    ...items.map((item) => TransactionTile(transaction: item, onEdit: () => onEdit(item), onDelete: () => controller.deleteTransaction(item.id), currencySymbol: controller.currencySymbol)),
  ])));
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/ledger_transaction.dart';
import '../services/ledger_controller.dart';
import '../widgets/category_bars.dart';
import '../widgets/category_donut.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key, required this.controller});
  final LedgerController controller;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final List<DateTime> months = List.generate(6, (index) => DateTime(now.year, now.month - index)).reversed.toList();
    final double maxValue = months.map((month) => controller.expenseForMonth(month)).fold<double>(1, (a,b) => a > b ? a : b);
    final List<LedgerTransaction> expenses = controller.transactionsForMonth(now).where((item) => item.type == TransactionType.expense).toList();
    final double total = expenses.fold(0, (sum, item) => sum + item.amount);
    final double average = expenses.isEmpty ? 0 : total / expenses.length;
    final LedgerTransaction? largest = controller.largestExpenseForMonth(now);
    final double income = controller.incomeForMonth(now);
    final Map<String,double> categories = controller.expensesByCategory(now);

    return ListView(padding: const EdgeInsets.all(24), children: <Widget>[
      Text('Reports', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      Text('Understand how your money changes over time.', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height: 22),
      Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text('Six-month expense trend', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)), const SizedBox(height: 26),
        SizedBox(height: 230, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: months.map((month) {
          final double amount = controller.expenseForMonth(month);
          final double ratio = amount / maxValue;
          return Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Column(mainAxisAlignment: MainAxisAlignment.end, children: <Widget>[
            Text(controller.money(amount, decimalDigits: 0), style: Theme.of(context).textTheme.labelSmall), const SizedBox(height: 6),
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: ratio.clamp(.04, 1.0).toDouble()),
                  duration: const Duration(milliseconds: 700),
                  builder: (BuildContext context, double value, Widget? child) {
                    return FractionallySizedBox(
                      heightFactor: value,
                      widthFactor: .72,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8), Text(DateFormat('MMM').format(month)),
          ])));
        }).toList())),
      ]))),
      const SizedBox(height: 18),
      LayoutBuilder(builder: (_, constraints) {
        final bool wide = constraints.maxWidth >= 800;
        final Widget breakdown = Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text('Category distribution', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)), const SizedBox(height: 18),
          Center(child: CategoryDonut(values: categories, centerLabel: controller.money(total, decimalDigits: 0))), const SizedBox(height: 18), CategoryBars(values: categories),
        ])));
        final Widget insights = Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text('Quick insights', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)), const SizedBox(height: 18),
          _Row(icon: Icons.south_west_rounded, label: 'Monthly income', value: controller.money(income)),
          _Row(icon: Icons.north_east_rounded, label: 'Monthly expenses', value: controller.money(total)),
          _Row(icon: Icons.analytics_rounded, label: 'Average expense', value: controller.money(average)),
          _Row(icon: Icons.trending_up_rounded, label: 'Largest expense', value: largest == null ? controller.money(0) : controller.money(largest.amount)),
          _Row(icon: Icons.calendar_today_rounded, label: 'Average daily spend', value: controller.money(controller.averageDailySpend(now))),
          _Row(icon: Icons.savings_rounded, label: 'Monthly budget', value: controller.money(controller.monthlyBudget)),
        ])));
        return wide ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[Expanded(child: breakdown), const SizedBox(width: 18), Expanded(child: insights)]) : Column(children: <Widget>[breakdown, const SizedBox(height: 18), insights]);
      }),
    ]);
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value});
  final IconData icon; final String label; final String value;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 18), child: Row(children: <Widget>[Icon(icon, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 12), Expanded(child: Text(label)), Text(value, style: const TextStyle(fontWeight: FontWeight.w800))]));
}

import 'package:flutter/material.dart';

import '../models/ledger_transaction.dart';
import '../services/ledger_controller.dart';
import '../widgets/brand_mark.dart';
import 'dashboard_screen.dart';
import 'goals_screen.dart';
import 'recurring_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'transaction_form.dart';
import 'transactions_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});
  final LedgerController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  Future<void> _openForm([LedgerTransaction? existing]) async {
    final LedgerTransaction? result = await showModalBottomSheet<LedgerTransaction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 620),
      builder: (BuildContext context) => TransactionForm(existing: existing, controller: widget.controller),
    );
    if (result != null) await widget.controller.saveTransaction(result);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      DashboardScreen(controller: widget.controller, onEdit: _openForm, onAdd: _openForm),
      TransactionsScreen(controller: widget.controller, onEdit: _openForm),
      ReportsScreen(controller: widget.controller),
      GoalsScreen(controller: widget.controller),
      RecurringScreen(controller: widget.controller),
      SettingsScreen(controller: widget.controller),
    ];

    return LayoutBuilder(builder: (BuildContext context, BoxConstraints constraints) {
      final bool desktop = constraints.maxWidth >= 860;
      final Widget body = AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: SlideTransition(position: Tween(begin: const Offset(.015, 0), end: Offset.zero).animate(animation), child: child)),
        child: KeyedSubtree(key: ValueKey<int>(_index), child: pages[_index]),
      );

      if (desktop) {
        return Scaffold(
          body: Row(children: <Widget>[
            NavigationRail(
              extended: constraints.maxWidth >= 1180,
              minExtendedWidth: 238,
              leading: Padding(padding: const EdgeInsets.fromLTRB(12, 18, 12, 28), child: BrandMark(showName: constraints.maxWidth >= 1180)),
              selectedIndex: _index,
              onDestinationSelected: (int value) => setState(() => _index = value),
              destinations: const <NavigationRailDestination>[
                NavigationRailDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: Text('Dashboard')),
                NavigationRailDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded), label: Text('Transactions')),
                NavigationRailDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart_rounded), label: Text('Reports')),
                NavigationRailDestination(icon: Icon(Icons.savings_outlined), selectedIcon: Icon(Icons.savings_rounded), label: Text('Goals')),
                NavigationRailDestination(icon: Icon(Icons.event_repeat_outlined), selectedIcon: Icon(Icons.event_repeat_rounded), label: Text('Recurring')),
                NavigationRailDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings_rounded), label: Text('Settings')),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ]),
          floatingActionButton: _index == 5 ? null : FloatingActionButton.extended(onPressed: _openForm, icon: const Icon(Icons.add_rounded), label: const Text('Add transaction')),
        );
      }

      return Scaffold(
        appBar: AppBar(title: const BrandMark(size: 36)),
        body: body,
        floatingActionButton: _index == 5 ? null : FloatingActionButton(onPressed: _openForm, child: const Icon(Icons.add_rounded)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (int value) => setState(() => _index = value),
          destinations: const <NavigationDestination>[
            NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded), label: 'Records'),
            NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart_rounded), label: 'Reports'),
            NavigationDestination(icon: Icon(Icons.savings_outlined), selectedIcon: Icon(Icons.savings_rounded), label: 'Goals'),
            NavigationDestination(icon: Icon(Icons.event_repeat_outlined), selectedIcon: Icon(Icons.event_repeat_rounded), label: 'Repeat'),
            NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings_rounded), label: 'Settings'),
          ],
        ),
      );
    });
  }
}

import 'package:flutter/material.dart';
import '../screens/analysis_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/debts_screen.dart';
import '../screens/profile_settings_screen.dart';
import '../screens/transactions_list_screen.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import 'bottom_nav.dart';
import 'nav_destinations.dart';
import 'quick_add_sheet.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  static const _screens = <Widget>[
    DashboardScreen(),
    TransactionsListScreen(),
    DebtsScreen(),
    AnalysisScreen(),
    ProfileSettingsScreen(),
  ];

  // Tombol Catat hanya muncul di tab yang berisi daftar, supaya tidak menutupi form.
  static const _tabsWithAdd = {tabHome, tabTransactions, tabDebts};

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: shellTab,
      builder: (context, index, _) {
        final body = IndexedStack(index: index, children: _screens);
        return context.useRailNavigation
            ? _wide(context, index, body)
            : _narrow(context, index, body);
      },
    );
  }

  Widget _narrow(BuildContext context, int index, Widget body) {
    return Scaffold(
      body: body,
      floatingActionButton: _tabsWithAdd.contains(index)
          ? FloatingActionButton.extended(
              heroTag: 'fab-main',
              onPressed: () => showQuickAddSheet(context),
              icon: const Icon(Icons.add),
              label: const Text('Catat'),
            )
          : null,
      bottomNavigationBar: FlundsBottomNav(
        currentIndex: index,
        onTap: (i) => shellTab.value = i,
      ),
    );
  }

  Widget _wide(BuildContext context, int index, Widget body) {
    final pal = context.pal;
    final extended = context.isExpanded;

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: index,
            extended: extended,
            scrollable: true,
            labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
            onDestinationSelected: (i) => shellTab.value = i,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: pal.primary, borderRadius: BorderRadius.circular(12)),
                    alignment: Alignment.center,
                    child: Icon(Icons.eco_outlined, color: pal.onPrimary, size: 20),
                  ),
                  const SizedBox(height: 18),
                  if (extended)
                    FloatingActionButton.extended(
                      heroTag: 'fab-rail',
                      onPressed: () => showQuickAddSheet(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Catat'),
                    )
                  else
                    FloatingActionButton(
                      heroTag: 'fab-rail',
                      tooltip: 'Catat',
                      onPressed: () => showQuickAddSheet(context),
                      child: const Icon(Icons.add),
                    ),
                ],
              ),
            ),
            destinations: [
              for (final d in flundsDestinations)
                NavigationRailDestination(
                  icon: Icon(d.icon),
                  selectedIcon: Icon(d.activeIcon),
                  label: Text(d.label),
                ),
            ],
          ),
          VerticalDivider(width: 1, color: pal.line),
          Expanded(child: body),
        ],
      ),
    );
  }
}

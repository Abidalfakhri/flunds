import 'package:flutter/material.dart';

class FlundsDestination {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const FlundsDestination({required this.label, required this.icon, required this.activeIcon});
}

const int tabHome = 0;
const int tabTransactions = 1;
const int tabDebts = 2;
const int tabAnalysis = 3;
const int tabAccount = 4;

const List<FlundsDestination> flundsDestinations = [
  FlundsDestination(label: 'Beranda', icon: Icons.home_outlined, activeIcon: Icons.home_filled),
  FlundsDestination(label: 'Transaksi', icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long),
  FlundsDestination(label: 'Utang', icon: Icons.handshake_outlined, activeIcon: Icons.handshake),
  FlundsDestination(label: 'Analisis', icon: Icons.analytics_outlined, activeIcon: Icons.analytics),
  FlundsDestination(label: 'Akun', icon: Icons.person_outline, activeIcon: Icons.person),
];

final ValueNotifier<int> shellTab = ValueNotifier<int>(tabHome);

/// Menutup layar yang sedang terbuka lalu pindah ke tab di navigasi utama.
void goToTab(BuildContext context, int tab) {
  Navigator.of(context).popUntil((route) => route.isFirst);
  shellTab.value = tab;
}

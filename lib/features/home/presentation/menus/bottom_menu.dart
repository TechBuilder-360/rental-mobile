import 'package:flutter/material.dart';

import '../screens/pages/alerts_page.dart';
import '../screens/pages/home_page.dart';
import '../screens/pages/pay_rent_page.dart';
import '../screens/pages/profile_page.dart';

/// Returns the bottom navigation destinations for the tenant app shell.
List<NavigationDestination> homeBottomMenuDestinations() {
  return const [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.wallet_outlined),
      selectedIcon: Icon(Icons.wallet),
      label: 'Pay rent',
    ),
    NavigationDestination(
      icon: Icon(Icons.notifications_outlined),
      selectedIcon: Icon(Icons.notifications),
      label: 'Alerts',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: 'Profile',
    ),
  ];
}

/// Builds the tenant shell tab pages with tab-switching callbacks wired between flows.
List<Widget> buildHomePages({required ValueChanged<int> onSelectTab}) {
  return [
    HomePage(
      onApproveTransfer: () => onSelectTab(1),
      onNotificationsTap: () => onSelectTab(2),
    ),
    PayRentPage(
      onCancel: () => onSelectTab(0),
      onStartNewGoal: () => onSelectTab(0),
    ),
    AlertsPage(onBack: () => onSelectTab(0)),
    ProfilePage(onBack: () => onSelectTab(0)),
  ];
}

import 'package:flutter/material.dart';

import '../../../home/presentation/screens/pages/alerts_page.dart';
import '../../../home/presentation/screens/pages/profile_page.dart';
import '../screens/pages/agent_home_page.dart';
import '../screens/pages/vacancies_page.dart';

/// Returns the bottom navigation destinations for the agent app shell.
List<NavigationDestination> agentBottomMenuDestinations() {
  return const [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    NavigationDestination(
      icon: Icon(Icons.search_outlined),
      selectedIcon: Icon(Icons.search),
      label: 'Vacancies',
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

/// Builds the agent shell tab pages with tab-switching callbacks wired between flows.
List<Widget> buildAgentPages({
  required ValueChanged<int> onSelectTab,
  DateTime? now,
  VoidCallback? onBrowseVacancies,
}) {
  return [
    AgentHomePage(
      now: now,
      onBrowseVacancies: onBrowseVacancies ?? () => onSelectTab(1),
    ),
    VacanciesPage(onBack: () => onSelectTab(0)),
    AlertsPage(onBack: () => onSelectTab(0)),
    ProfilePage(
      role: ProfileRole.agent,
      onBack: () => onSelectTab(0),
    ),
  ];
}

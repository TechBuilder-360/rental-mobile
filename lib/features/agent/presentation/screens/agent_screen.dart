import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../menus/agent_bottom_menu.dart';

/// Agent shell screen hosting the bottom navigation bar and tab pages.
class AgentScreen extends StatefulWidget {
  const AgentScreen({
    this.now,
    this.onBrowseVacancies,
    super.key,
  });

  /// Optional timestamp override for testing time-of-day greetings.
  final DateTime? now;
  final VoidCallback? onBrowseVacancies;

  @override
  State<AgentScreen> createState() => _AgentScreenState();
}

class _AgentScreenState extends State<AgentScreen> {
  int selectedIndex = 0;

  void _selectTab(int index) {
    if (selectedIndex == index) return;
    setState(() => selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = buildAgentPages(
      onSelectTab: _selectTab,
      now: widget.now,
      onBrowseVacancies: widget.onBrowseVacancies,
    );

    return Scaffold(
      backgroundColor: AppColors.greenForeground,
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.greenBackground.withValues(alpha: 0.16),
        selectedIndex: selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: agentBottomMenuDestinations(),
      ),
    );
  }
}

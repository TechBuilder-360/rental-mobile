import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../menus/bottom_menu.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  void _selectTab(int index) {
    if (selectedIndex == index) return;
    setState(() => selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = buildHomePages(onSelectTab: _selectTab);

    return Scaffold(
      backgroundColor: AppColors.greenForeground,
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.greenBackground.withValues(alpha: 0.16),
        selectedIndex: selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: homeBottomMenuDestinations(),
      ),
    );
  }
}

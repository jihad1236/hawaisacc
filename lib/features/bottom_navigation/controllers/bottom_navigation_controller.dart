import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:hawiisaac/features/loggin/controller/logging_controller.dart';

class NavTabItem {
  const NavTabItem({
    required this.label,
    required this.activeIcon,
    required this.inactiveIcon,
  });

  final String label;
  final IconData activeIcon;
  final IconData inactiveIcon;
}

class BottomNavigationController extends GetxController {
  final RxInt _currentIndex = 0.obs;
  int get currentIndex => _currentIndex.value;

  final List<NavTabItem> tabs = const <NavTabItem>[
    NavTabItem(
      label: 'Home',
      activeIcon: Icons.home_rounded,
      inactiveIcon: Icons.home_outlined,
    ),
    NavTabItem(
      label: 'Workouts',
      activeIcon: Icons.fitness_center_rounded,
      inactiveIcon: Icons.fitness_center_outlined,
    ),
    NavTabItem(
      label: 'Scan',
      activeIcon: Icons.qr_code_scanner_rounded,
      inactiveIcon: Icons.qr_code_scanner_rounded,
    ),
    NavTabItem(
      label: 'Progress',
      activeIcon: Icons.bar_chart_rounded,
      inactiveIcon: Icons.bar_chart_outlined,
    ),
    NavTabItem(
      label: 'Profile',
      activeIcon: Icons.person_rounded,
      inactiveIcon: Icons.person_outline_rounded,
    ),
  ];

  bool isTabActive(int index) => _currentIndex.value == index;

  void onTabTapped(int index) {
    HapticFeedback.selectionClick();
    changeTab(index);
  }

  void changeTab(int index) {
    if (index < 0 || index >= tabs.length) return;
    if (_currentIndex.value != index) {
      _currentIndex.value = index;
    }
    // Auto-refresh active session if LoggingController is registered
    if (index == 1 && Get.isRegistered<LoggingController>()) {
      Get.find<LoggingController>().loadActiveSession(showLoading: false);
    }
  }

  @override
  void onInit() {
    super.onInit();
    debugPrint('BottomNavigationController initialized');
  }

  @override
  void onClose() {
    super.onClose();
    debugPrint('BottomNavigationController disposed');
  }
}

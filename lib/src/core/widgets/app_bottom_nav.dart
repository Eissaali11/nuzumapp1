import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';

/// Unified bottom navigation bar used across all main screens.
///
/// [selectedIndex]: the active tab (0=Home, 1=Attendance, 2=Requests,
/// 3=Vehicles, 4=Account). Pass -1 when the current screen is not one of
/// the main tabs (e.g. Notifications).
///
/// [onTabTap]: called with the tab index that was tapped.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTabTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTabTap;

  static const _icons = [
    Icons.home,
    Icons.schedule,
    Icons.description,
    Icons.directions_car,
    Icons.person,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [
      l10n.bottomNavHome,
      l10n.bottomNavAttendance,
      l10n.bottomNavRequests,
      l10n.bottomNavVehicles,
      l10n.bottomNavAccount,
    ];

    const unselected = Color(0xFF94A3B8);
    const selected = Color(0xFF1A6B5C);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 10),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(labels.length, (index) {
            final isSelected = index == selectedIndex;
            final color = isSelected ? selected : unselected;
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onTabTap(index),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_icons[index], color: color, fill: isSelected ? 1 : 0),
                    const SizedBox(height: 2),
                    Text(
                      labels[index],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

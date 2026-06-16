import 'package:flutter/material.dart';
import 'package:untitled1/Homepage/account.dart';
import 'booking.dart';

import 'homepage.dart';

// ── Brand tokens (shared across all screens) ──────────────────────────────────
class AppColors {
  static const bg         = Color(0xFF0D0D0D);
  static const surface    = Color(0xFF1A1A1A);
  static const surfaceAlt = Color(0xFF242424);
  static const red        = Color(0xFFB71C1C);
  static const redLight   = Color(0xFFE53935);
  static const gold       = Color(0xFFFFD700);
  static const textPrimary   = Color(0xFFF5F5F5);
  static const textSecondary = Color(0xFF9E9E9E);
  static const border     = Color(0xFF2C2C2C);
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomePage(),
    BookingPage(),
    Account(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

// ── Custom bottom navigation bar ──────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const items = [
      (icon: Icons.home_outlined,      activeIcon: Icons.home_rounded,          label: 'Home'),
      (icon: Icons.calendar_today_outlined, activeIcon: Icons.calendar_today,   label: 'Booking'),
      (icon: Icons.person_outline,     activeIcon: Icons.person,                label: 'Account'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(items.length, (i) {
              final item    = items[i];
              final active  = i == currentIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // active pill indicator
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width:  active ? 32 : 0,
                          height: 3,
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: AppColors.red,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Icon(
                          active ? item.activeIcon : item.icon,
                          color: active ? AppColors.red : AppColors.textSecondary,
                          size: 22,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          style: TextStyle(
                            color: active ? AppColors.red : AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
import 'dart:ui';
import 'package:flutter/material.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/study/presentation/study_screen.dart';
import '../../features/habits/presentation/habits_screen.dart';
import '../../features/gym/presentation/gym_screen.dart';
import '../../features/assistant/presentation/chat_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../theme/app_colors.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    StudyScreen(),
    HabitsScreen(),
    GymScreen(),
    ChatScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.78),
              border: const Border(
                top: BorderSide(color: AppColors.surfaceBorder, width: 1),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              destinations: const [
                NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
                NavigationDestination(icon: Icon(Icons.book), label: 'Study'),
                NavigationDestination(icon: Icon(Icons.check_circle), label: 'Habits'),
                NavigationDestination(icon: Icon(Icons.fitness_center), label: 'Gym'),
                NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'AI'),
                NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

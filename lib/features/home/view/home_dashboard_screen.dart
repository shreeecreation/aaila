import 'package:aaila/config/app_colors.dart';
import 'package:aaila/features/home/view/home_screen.dart';
import 'package:aaila/features/home/view/order_history_screen.dart';
import 'package:aaila/features/profile/view/profile_screen.dart';
import 'package:aaila/features/settings/view/notification_screen.dart';
import 'package:flutter/material.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomeScreen(),
    const OrderHistoryScreen(),
    const NotificationScreen(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _BottomIcon(
                icon: Icons.home_outlined,
                index: 0,
                selectedIndex: _selectedIndex,
                onTap: _onItemTapped,
              ),
              _BottomIcon(
                icon: Icons.shopping_bag_outlined,
                index: 1,
                selectedIndex: _selectedIndex,
                onTap: _onItemTapped,
              ),
              _BottomIcon(
                icon: Icons.notifications_outlined,
                index: 2,
                selectedIndex: _selectedIndex,
                onTap: _onItemTapped,
              ),
              _BottomIcon(
                icon: Icons.person_outline,
                index: 3,
                selectedIndex: _selectedIndex,
                onTap: _onItemTapped,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomIcon extends StatelessWidget {
  final IconData icon;
  final int index;
  final int selectedIndex;
  final Function(int) onTap;

  const _BottomIcon({
    required this.icon,
    required this.index,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == selectedIndex;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 60,
        child: Icon(
          icon,
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.grey,
        ),
      ),
    );
  }
}

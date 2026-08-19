import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../constants/app_colors.dart';
import '../../injection_container.dart';
import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/vehicles/presentation/cubit/vehicle_list_cubit.dart';
import '../../features/vehicles/presentation/pages/vehicle_list_page.dart';
import '../../features/trips/presentation/cubit/trip_cubit.dart';
import '../../features/trips/presentation/pages/trip_history_page.dart';
import '../../features/analytics/presentation/pages/analytics_page.dart';
import '../../features/more/presentation/pages/more_page.dart';

/// Root shell hosting the bottom navigation bar:
/// Dashboard | Vehicles | Trips | Analytics | More
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  late final List<Widget> _pages = [
    BlocProvider(
      create: (_) => sl<DashboardCubit>(),
      child: const DashboardPage(),
    ),
    BlocProvider(
      create: (_) => sl<VehicleListCubit>(),
      child: const VehicleListPage(),
    ),
    BlocProvider(
      create: (_) => sl<TripCubit>(),
      child: const TripHistoryPage(),
    ),
    BlocProvider(
      create: (_) => sl<DashboardCubit>(),
      child: const AnalyticsPage(),
    ),
    const MorePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        child: IndexedStack(
          key: ValueKey(_currentIndex),
          index: _currentIndex,
          children: _pages,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(0, Icons.space_dashboard_rounded, 'Dashboard'),
                _navItem(1, Icons.local_shipping_rounded, 'Vehicles'),
                _navItem(2, Icons.route_rounded, 'Trips'),
                _navItem(3, Icons.bar_chart_rounded, 'Analytics'),
                _navItem(4, Icons.grid_view_rounded, 'More'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _currentIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.15 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  icon,
                  color: isSelected ? AppColors.primary : AppColors.textTertiary,
                  size: 24,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? AppColors.primary : AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:venuemate_app/features/discovery/presentation/discovery_screen.dart';
import 'package:venuemate_app/features/profile/presentation/profile_screen.dart';
import 'package:venuemate_app/features/bookings/presentation/my_bookings_screen.dart';
import 'package:venuemate_app/features/explore/presentation/explore_screen.dart';
import 'package:venuemate_app/core/providers/navigation_provider.dart';

class MainLayoutScreen extends ConsumerWidget {
  const MainLayoutScreen({super.key});

  final List<Widget> _pages = const [
    DiscoveryScreen(),
    ExploreScreen(),
    MyBookingsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(mainTabIndexProvider);
    const primaryColor = Color(0xFF064E3B);
    
    return PlatformScaffold(
      body: _pages[currentIndex],
      bottomNavBar: PlatformNavBar(
        currentIndex: currentIndex,
        itemChanged: (index) => ref.read(mainTabIndexProvider.notifier).setIndex(index),
        items: [
          BottomNavigationBarItem(
            icon: Icon(PlatformIcons(context).home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            label: 'Explore',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_rounded),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(PlatformIcons(context).person),
            label: 'Profile',
          ),
        ],
        material: (_, __) => MaterialNavBarData(
          type: BottomNavigationBarType.fixed,
          selectedItemColor: primaryColor,
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          elevation: 8,
        ),
        cupertino: (_, __) => CupertinoTabBarData(
          activeColor: primaryColor,
          inactiveColor: Colors.grey,
          backgroundColor: Colors.white.withOpacity(0.9),
        ),
      ),
    );
  }
}

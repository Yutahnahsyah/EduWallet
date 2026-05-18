import 'package:flutter/material.dart';
import 'features/nav_home/home_page.dart';
import 'features/nav_scanner/scan_page.dart';
import 'features/nav_school/school_page.dart';
import 'features/nav_profile/profile_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1E60D5);

    final String userEmail =
        ModalRoute.of(context)?.settings.arguments as String? ?? 'Guest';

    final List<Widget> pages = [
      HomePage(userEmail: userEmail),
      ScanPage(isActive: _currentIndex == 1),
      const SchoolPage(),
      ProfilePage(userEmail: userEmail),
    ];

    return Theme(
      data: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.grey[50],
          indicatorColor: primaryBlue.withValues(alpha: 0.15),
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(
              color: Colors.black87,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: primaryBlue);
            }
            return const IconThemeData(color: Colors.black54);
          }),
        ),
      ),
      child: Scaffold(
        body: SafeArea(
          top: false,
          child: IndexedStack(index: _currentIndex, children: pages),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(
              icon: Icon(Icons.qr_code_scanner),
              label: 'Scanner',
            ),
            NavigationDestination(icon: Icon(Icons.school), label: 'School'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

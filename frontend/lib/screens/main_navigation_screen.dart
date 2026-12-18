import 'package:flutter/material.dart';
import '../generated/l10n/app_localizations.dart';
import '../themes/seasonal_theme.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int? initialLaneId;

  const MainNavigationScreen({super.key, this.initialLaneId});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  late final List<Widget> _screens = [
    HomeScreen(initialLaneId: widget.initialLaneId),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final seasonal = SeasonalTheme.of(context);
    final palette = seasonal?.paletteFor(Theme.of(context).brightness);

    final navBar = BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) {
        if (index == _currentIndex) {
          return;
        }
        setState(() {
          _currentIndex = index;
        });
      },
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home),
          label: l10n.navRoutes,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.person),
          label: l10n.navProfile,
        ),
      ],
    );

    return Scaffold(
      body: SeasonalStage(
        child: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
      ),
      bottomNavigationBar: palette == null
          ? navBar
          : DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: palette.appBarAccent.withValues(alpha: 0.65),
                    width: 1.5,
                  ),
                ),
              ),
              child: navBar,
            ),
    );
  }
}

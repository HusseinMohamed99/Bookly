import 'package:raff/core/extensions/context_extensions.dart';
import 'package:raff/core/theme/app_colors.dart';
import 'package:raff/core/widgets/raff_icons.dart';
import 'package:raff/features/Home/presentation/views/widgets/home_view_body.dart';
import 'package:raff/features/Library/presentation/views/library_view.dart';
import 'package:raff/features/Search/presentation/views/widgets/search_view_body.dart';
import 'package:flutter/material.dart';

/// App shell: الرئيسية / بحث / رفّي.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedIndex = 0;

  void _selectTab(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: <Widget>[
            HomeViewBody(onSearchTap: () => _selectTab(1)),
            const SearchViewBody(),
            const LibraryViewBody(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        backgroundColor: AppColors.navyLight,
        indicatorColor: Colors.transparent,
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(
              Icons.auto_stories_outlined,
              color: AppColors.muted,
            ),
            selectedIcon: const RaffIconBadge(
              icon: Icons.auto_stories_rounded,
              filled: true,
              size: 42,
              iconSize: 22,
            ),
            label: strings.navHome,
          ),
          NavigationDestination(
            icon: const Icon(
              Icons.manage_search_rounded,
              color: AppColors.muted,
            ),
            selectedIcon: const RaffIconBadge(
              icon: Icons.manage_search_rounded,
              filled: true,
              size: 42,
              iconSize: 22,
            ),
            label: strings.navSearch,
          ),
          NavigationDestination(
            icon: const Icon(Icons.shelves, color: AppColors.muted),
            selectedIcon: const RaffIconBadge(
              icon: Icons.shelves,
              filled: true,
              size: 42,
              iconSize: 22,
            ),
            label: strings.navShelf,
          ),
        ],
      ),
    );
  }
}

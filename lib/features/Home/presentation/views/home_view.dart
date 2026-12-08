import 'package:raff/core/localization/app_strings.dart';
import 'package:raff/core/utils/color_manager.dart';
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
    final strings = AppStrings.of(context);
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
        backgroundColor: ColorManager.navyLight,
        indicatorColor: ColorManager.coral,
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(
              Icons.home_rounded,
              color: ColorManager.navy,
            ),
            label: strings.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.search_rounded),
            selectedIcon: const Icon(
              Icons.search_rounded,
              color: ColorManager.navy,
            ),
            label: strings.navSearch,
          ),
          NavigationDestination(
            icon: const Icon(Icons.shelves),
            selectedIcon: const Icon(
              Icons.shelves,
              color: ColorManager.navy,
            ),
            label: strings.navShelf,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../state/booking_controller.dart';
import 'room_list_screen.dart';
import 'booking_summary_screen.dart';
import 'profile_screen.dart';

class HomeShell extends StatefulWidget {
  final BookingController controller;

  const HomeShell({super.key, required this.controller});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.initializeRooms();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final pages = [
          RoomListScreen(controller: widget.controller),
          BookingSummaryScreen(controller: widget.controller),
          ProfileScreen(controller: widget.controller),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Text('${l10n.appTitle} (#044)'),
            actions: [
              Row(
                children: [
                  Icon(
                    widget.controller.isDarkMode
                        ? Icons.dark_mode
                        : Icons.light_mode,
                    size: 20,
                  ),
                  Switch(
                    value: widget.controller.isDarkMode,
                    onChanged: widget.controller.toggleTheme,
                  ),
                ],
              ),
            ],
          ),
          body: pages[_selectedIndex],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.list_alt),
                label: l10n.roomList,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.bookmark_added),
                label: l10n.summaryTab,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person),
                label: l10n.profileTab,
              ),
            ],
          ),
        );
      },
    );
  }
}

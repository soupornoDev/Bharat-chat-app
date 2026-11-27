import 'package:flutter/material.dart';
import '../../core/models/app_models.dart';
import '../../core/theme/app_tokens.dart';
import '../messaging/home_chats_screen.dart';
import '../messaging/individual_chat_screen.dart';
import '../settings/user_profile_screen.dart';
import '../social/broadcast_channels_screen.dart';
import '../social/call_history_screen.dart';
import '../social/group_chat_screen.dart';
import '../social/status_updates_screen.dart';

/// Adaptive 5-Tab Navigation Shell (Phones, Tablets, Windows, TV)
class BcAppShell extends StatefulWidget {
  const BcAppShell({super.key});

  @override
  State<BcAppShell> createState() => _BcAppShellState();
}

class _BcAppShellState extends State<BcAppShell> {
  int _tabIndex = 0;
  ChatThread _selectedThread = BcMockData.chats.first;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= BcTokens.tabletBreakpoint;

    Widget bodyForTab() {
      switch (_tabIndex) {
        case 0:
          if (isWide) {
            return Row(
              children: [
                SizedBox(
                  width: 360,
                  child: HomeChatsScreen(
                    selectedThreadId: _selectedThread.id,
                    onSelectThread: (t) => setState(() => _selectedThread = t),
                  ),
                ),
                VerticalDivider(width: 1, color: context.bc.border),
                Expanded(
                  child: _selectedThread.isGroup
                      ? GroupChatScreen(thread: _selectedThread)
                      : IndividualChatScreen(thread: _selectedThread, embedded: true),
                ),
              ],
            );
          }
          return const HomeChatsScreen();
        case 1:
          return const StatusUpdatesScreen();
        case 2:
          return const BroadcastChannelsScreen();
        case 3:
          return const CallHistoryScreen();
        default:
          return const UserProfileScreen();
      }
    }

    const destinations = [
      NavigationDestination(icon: Icon(Icons.chat_bubble_outline_rounded), selectedIcon: Icon(Icons.chat_bubble_rounded), label: 'Chats'),
      NavigationDestination(icon: Icon(Icons.donut_large_rounded), selectedIcon: Icon(Icons.donut_large_rounded), label: 'Updates'),
      NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups_rounded), label: 'Communities'),
      NavigationDestination(icon: Icon(Icons.call_outlined), selectedIcon: Icon(Icons.call_rounded), label: 'Calls'),
      NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Profile'),
    ];

    if (isWide) {
      return Scaffold(
        backgroundColor: context.bc.bg,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _tabIndex,
              onDestinationSelected: (i) => setState(() => _tabIndex = i),
              backgroundColor: context.bc.surface,
              indicatorColor: context.bc.accent.withValues(alpha: 0.2),
              labelType: width >= BcTokens.desktopBreakpoint ? NavigationRailLabelType.all : NavigationRailLabelType.selected,
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.chat_bubble_outline_rounded), selectedIcon: Icon(Icons.chat_bubble_rounded), label: Text('Chats')),
                NavigationRailDestination(icon: Icon(Icons.donut_large_rounded), selectedIcon: Icon(Icons.donut_large_rounded), label: Text('Updates')),
                NavigationRailDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups_rounded), label: Text('Communities')),
                NavigationRailDestination(icon: Icon(Icons.call_outlined), selectedIcon: Icon(Icons.call_rounded), label: Text('Calls')),
                NavigationRailDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: Text('Profile')),
              ],
            ),
            VerticalDivider(width: 1, color: context.bc.border),
            Expanded(child: bodyForTab()),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: context.bc.bg,
      body: AnimatedSwitcher(
        duration: BcTokens.fast,
        child: KeyedSubtree(key: ValueKey(_tabIndex), child: bodyForTab()),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        backgroundColor: context.bc.surface,
        indicatorColor: context.bc.accent.withValues(alpha: 0.2),
        destinations: destinations,
      ),
    );
  }
}

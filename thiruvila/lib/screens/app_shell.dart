import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/thiruvila_logo.dart';
import 'budget_screen.dart';
import 'events_screen.dart';
import 'family_screen.dart';
import 'guests_screen.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'shopping_screen.dart';
import 'tasks_screen.dart';

/// Navigation destinations across mobile BottomNavigationBar & tablet/desktop NavigationRail.
enum AppDestination {
  home('Home', Icons.home_rounded),
  events('Events', Icons.celebration_rounded),
  tasks('Tasks', Icons.checklist_rounded),
  budget('Budget', Icons.pie_chart_rounded),
  shopping('Shopping', Icons.shopping_bag_rounded),
  family('Family', Icons.family_restroom_rounded),
  guests('Guests', Icons.people_alt_rounded);

  const AppDestination(this.label, this.icon);
  final String label;
  final IconData icon;
}

class AppShell extends StatefulWidget {
  final AppState appState;
  const AppShell({super.key, required this.appState});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppDestination _current = AppDestination.home;
  String? _preselectedEventId;

  void _navigateTo(AppDestination dest, {String? eventId}) {
    setState(() {
      _current = dest;
      if (eventId != null) _preselectedEventId = eventId;
    });
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => NotificationsScreen(appState: widget.appState)),
    );
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfileScreen(
          appState: widget.appState,
          onOpenFamily: () {
            Navigator.pop(context);
            _navigateTo(AppDestination.family);
          },
        ),
      ),
    );
  }

  void _openMoreSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'More Planners',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              _MoreTile(
                icon: Icons.shopping_bag_rounded,
                color: ThiruvilaColors.orange,
                title: 'Shopping Lists',
                subtitle: 'Groceries, decorations, clothing, gifts & essentials',
                onTap: () {
                  Navigator.pop(ctx);
                  _navigateTo(AppDestination.shopping);
                },
              ),
              _MoreTile(
                icon: Icons.family_restroom_rounded,
                color: ThiruvilaColors.teal,
                title: 'Family Members',
                subtitle: 'Assign tasks & track everyone’s progress',
                onTap: () {
                  Navigator.pop(ctx);
                  _navigateTo(AppDestination.family);
                },
              ),
              _MoreTile(
                icon: Icons.people_alt_rounded,
                color: ThiruvilaColors.maroon,
                title: 'Guest Management',
                subtitle: 'RSVP status, confirmed headcounts & arrangements',
                onTap: () {
                  Navigator.pop(ctx);
                  _navigateTo(AppDestination.guests);
                },
              ),
              _MoreTile(
                icon: Icons.notifications_active_rounded,
                color: ThiruvilaColors.goldDark,
                title: 'Reminders & Alerts',
                subtitle: 'Upcoming dates, pending tasks & custom reminders',
                onTap: () {
                  Navigator.pop(ctx);
                  _openNotifications();
                },
              ),
              _MoreTile(
                icon: Icons.settings_rounded,
                color: ThiruvilaColors.leafGreen,
                title: 'Household Profile & Settings',
                subtitle: 'Theme, sample data & account options',
                onTap: () {
                  Navigator.pop(ctx);
                  _openProfile();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return switch (_current) {
      AppDestination.home => HomeScreen(
          appState: widget.appState,
          onNavigate: _navigateTo,
          onOpenNotifications: _openNotifications,
          onOpenProfile: _openProfile,
        ),
      AppDestination.events => EventsScreen(
          appState: widget.appState,
          onNavigate: _navigateTo,
        ),
      AppDestination.tasks => TasksScreen(
          appState: widget.appState,
          initialEventId: _preselectedEventId,
        ),
      AppDestination.budget => BudgetScreen(
          appState: widget.appState,
          initialEventId: _preselectedEventId,
        ),
      AppDestination.shopping => ShoppingScreen(
          appState: widget.appState,
          initialEventId: _preselectedEventId,
        ),
      AppDestination.family => FamilyScreen(appState: widget.appState),
      AppDestination.guests => GuestsScreen(
          appState: widget.appState,
          initialEventId: _preselectedEventId,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 780;
    final unread = widget.appState.unreadNotificationCount;
    final smartCount = widget.appState.smartAlerts.length;
    final badgeCount = unread + (smartCount > 0 ? 1 : 0);

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _current.index,
              onDestinationSelected: (i) => _navigateTo(AppDestination.values[i]),
              extended: width >= 1140,
              minExtendedWidth: 230,
              leading: Padding(
                padding: const EdgeInsets.fromLTRB(10, 14, 10, 20),
                child: width >= 1140
                    ? const SizedBox(
                        width: 205,
                        child: ThiruvilaBrandHeader(logoSize: 34, showTagline: true),
                      )
                    : const ThiruvilaLogo(size: 40),
              ),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Reminders & Notifications',
                          onPressed: _openNotifications,
                          icon: Badge(
                            isLabelVisible: badgeCount > 0,
                            label: Text('$unread'),
                            child: const Icon(
                              Icons.notifications_rounded,
                              color: ThiruvilaColors.goldBright,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        IconButton(
                          tooltip: 'Household Profile',
                          onPressed: _openProfile,
                          icon: const Icon(
                            Icons.account_circle_rounded,
                            color: Color(0xFFE7C8B5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              destinations: AppDestination.values
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: _buildBody()),
          ],
        ),
      );
    }

    // Mobile Bottom Navigation (4 core + More sheet)
    final mobileIndex = switch (_current) {
      AppDestination.home => 0,
      AppDestination.events => 1,
      AppDestination.tasks => 2,
      AppDestination.budget => 3,
      _ => 4,
    };

    return Scaffold(
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: mobileIndex,
        onDestinationSelected: (i) {
          switch (i) {
            case 0:
              _navigateTo(AppDestination.home);
            case 1:
              _navigateTo(AppDestination.events);
            case 2:
              _navigateTo(AppDestination.tasks);
            case 3:
              _navigateTo(AppDestination.budget);
            case 4:
              _openMoreSheet();
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.celebration_rounded), label: 'Events'),
          NavigationDestination(icon: Icon(Icons.checklist_rounded), label: 'Tasks'),
          NavigationDestination(icon: Icon(Icons.pie_chart_rounded), label: 'Budget'),
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'More'),
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MoreTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

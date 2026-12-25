import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/festive_decor.dart';
import 'budget_screen.dart';
import 'events_screen.dart';
import 'guests_screen.dart';
import 'shopping_screen.dart';
import 'tasks_screen.dart';

/// Unified Event Hub with tabbed views for Overview, Tasks, Shopping, Budget & Guests.
class EventDetailScreen extends StatelessWidget {
  final AppState appState;
  final String eventId;

  const EventDetailScreen({
    super.key,
    required this.appState,
    required this.eventId,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final ev = appState.eventById(eventId);
        if (ev == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Event Details')),
            body: const Center(child: Text('This event has been removed.')),
          );
        }

        return DefaultTabController(
          length: 5,
          child: Scaffold(
            appBar: AppBar(
              title: Text(ev.name),
              actions: [
                IconButton(
                  tooltip: 'Edit Event',
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () => showEventFormSheet(context, appState, existing: ev),
                ),
                IconButton(
                  tooltip: 'Delete Event',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () async {
                    final ok = await confirmDeleteDialog(
                      context,
                      title: 'Delete Event?',
                      message:
                          'Delete "${ev.name}" and all its tasks, shopping items, expenses, and guests?',
                    );
                    if (ok && context.mounted) {
                      await appState.deleteEvent(ev.id);
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                ),
              ],
              bottom: const TabBar(
                isScrollable: true,
                indicatorColor: ThiruvilaColors.goldBright,
                indicatorWeight: 3,
                labelColor: ThiruvilaColors.goldBright,
                unselectedLabelColor: Color(0xFFEBD2BC),
                tabs: [
                  Tab(icon: Icon(Icons.dashboard_rounded, size: 18), text: 'Overview'),
                  Tab(icon: Icon(Icons.checklist_rounded, size: 18), text: 'Tasks'),
                  Tab(icon: Icon(Icons.shopping_bag_rounded, size: 18), text: 'Shopping'),
                  Tab(icon: Icon(Icons.pie_chart_rounded, size: 18), text: 'Budget'),
                  Tab(icon: Icon(Icons.people_alt_rounded, size: 18), text: 'Guests'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _OverviewTab(appState: appState, event: ev),
                TasksScreen(appState: appState, initialEventId: ev.id, embedded: true),
                ShoppingScreen(appState: appState, initialEventId: ev.id, embedded: true),
                BudgetScreen(appState: appState, initialEventId: ev.id, embedded: true),
                GuestsScreen(appState: appState, initialEventId: ev.id, embedded: true),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final AppState appState;
  final FestivalEvent event;

  const _OverviewTab({required this.appState, required this.event});

  @override
  Widget build(BuildContext context) {
    final tasks = appState.tasksForEvent(event.id);
    final doneTasks = tasks.where((t) => t.isCompleted).length;
    final shop = appState.shoppingForEvent(event.id);
    final boughtShop = shop.where((s) => s.isPurchased).length;
    final spent = appState.totalSpentForEvent(event.id);
    final remaining = event.budget - spent;
    final guests = appState.guestsForEvent(event.id);
    final confirmedHeads = appState.confirmedGuestsForEvent(event.id);

    return SingleChildScrollView(
      child: Column(
        children: [
          const ThoranamBorder(height: 14),
          ResponsiveBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Banner card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: ThiruvilaColors.heroGradient,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: ThiruvilaColors.gold.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: ThiruvilaColors.goldBright.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(event.type.icon, color: ThiruvilaColors.goldBright, size: 26),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.type.label,
                                  style: const TextStyle(
                                    color: ThiruvilaColors.goldBright,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                                Text(
                                  event.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 21,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              gradient: ThiruvilaColors.goldGradient,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              event.countdownLabel,
                              style: const TextStyle(
                                color: ThiruvilaColors.maroonDeep,
                                fontWeight: FontWeight.w900,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, size: 15, color: Color(0xFFF3DEC8)),
                          const SizedBox(width: 6),
                          Text(
                            '${formatShortDate(event.date)} at ${event.time}',
                            style: const TextStyle(color: Color(0xFFF3DEC8), fontSize: 13.5),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(Icons.place_rounded, size: 16, color: Color(0xFFF3DEC8)),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              event.location,
                              style: const TextStyle(color: Color(0xFFF3DEC8), fontSize: 13.5),
                            ),
                          ),
                        ],
                      ),
                      if (event.description.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          event.description,
                          style: const TextStyle(color: Color(0xFFFFF1E2), fontSize: 13.5, height: 1.45),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Stats grid
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 680 ? 4 : 2;
                    const spacing = 12.0;
                    final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        SizedBox(
                          width: w,
                          child: KpiCard(
                            icon: Icons.task_alt_rounded,
                            label: 'Tasks',
                            value: '$doneTasks/${tasks.length}',
                            subtitle: tasks.isEmpty
                                ? 'No tasks yet'
                                : '${((doneTasks / tasks.length) * 100).round()}% complete',
                            accent: ThiruvilaColors.orange,
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: KpiCard(
                            icon: Icons.shopping_bag_rounded,
                            label: 'Shopping',
                            value: '$boughtShop/${shop.length}',
                            subtitle: '${shop.length - boughtShop} remaining',
                            accent: ThiruvilaColors.teal,
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: KpiCard(
                            icon: Icons.account_balance_wallet_rounded,
                            label: remaining < 0 ? 'Over Budget' : 'Budget Left',
                            value: formatInr(remaining.abs()),
                            subtitle: 'of ${formatInr(event.budget)}',
                            accent: remaining < 0 ? ThiruvilaColors.crimson : ThiruvilaColors.goldDark,
                          ),
                        ),
                        SizedBox(
                          width: w,
                          child: KpiCard(
                            icon: Icons.people_alt_rounded,
                            label: 'Confirmed',
                            value: '$confirmedHeads',
                            subtitle: '${guests.length} groups invited',
                            accent: ThiruvilaColors.leafGreen,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),

                // 7 Checklist Category Summary
                const FestiveSectionHeader(title: 'Checklist Status by Category'),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: TaskCategory.values.map((cat) {
                        final list = tasks.where((t) => t.category == cat).toList();
                        final done = list.where((t) => t.isCompleted).length;
                        final pct = list.isEmpty ? 0.0 : done / list.length;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Icon(cat.icon, size: 18, color: cat.color),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 3,
                                child: Text(
                                  cat.label,
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: LinearProgressIndicator(
                                    value: pct,
                                    minHeight: 7,
                                    backgroundColor: Theme.of(context).colorScheme.outlineVariant,
                                    valueColor: AlwaysStoppedAnimation(cat.color),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 38,
                                child: Text(
                                  '$done/${list.length}',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

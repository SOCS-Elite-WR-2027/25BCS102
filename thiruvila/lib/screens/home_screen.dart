import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/festive_decor.dart';
import '../widgets/thiruvila_logo.dart';
import 'app_shell.dart';
import 'event_detail_screen.dart';
import 'events_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState appState;
  final void Function(AppDestination, {String? eventId}) onNavigate;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenProfile;

  const HomeScreen({
    super.key,
    required this.appState,
    required this.onNavigate,
    required this.onOpenNotifications,
    required this.onOpenProfile,
  });

  @override
  Widget build(BuildContext context) {
    final user = appState.user;
    final nextEv = appState.nextEvent;
    final upcoming = appState.upcomingEvents;
    final totalBudget = appState.totalBudgetAllEvents();
    final totalSpent = appState.totalSpentAllEvents();
    final unread = appState.unreadNotificationCount;
    final smartAlerts = appState.smartAlerts;
    final isWide = MediaQuery.sizeOf(context).width >= 820;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 66,
        title: const ThiruvilaBrandHeader(logoSize: 38, showTagline: true),
        actions: [
          IconButton(
            tooltip: 'Reminders & Alerts',
            onPressed: onOpenNotifications,
            icon: Badge(
              isLabelVisible: unread + smartAlerts.length > 0,
              backgroundColor: ThiruvilaColors.orange,
              label: Text(
                '${unread > 0 ? unread : smartAlerts.length}',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
              ),
              child: const Icon(Icons.notifications_rounded, color: ThiruvilaColors.goldBright),
            ),
          ),
          IconButton(
            tooltip: 'Account & Theme',
            onPressed: onOpenProfile,
            icon: const Icon(Icons.account_circle_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const ThoranamBorder(height: 16),
            ResponsiveBody(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Greeting row
                  Text(
                    'Vanakkam, ${user?.familyName ?? 'Family'} 🙏',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Plan every celebration together with peace of mind.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 16),

                  // Hero Next Event Countdown Banner
                  if (nextEv != null)
                    _HeroCountdownBanner(
                      event: nextEv,
                      taskProgress: appState.taskCompletionRateForEvent(nextEv.id),
                      completedTasks:
                          appState.tasksForEvent(nextEv.id).where((t) => t.isCompleted).length,
                      totalTasks: appState.tasksForEvent(nextEv.id).length,
                      spent: appState.totalSpentForEvent(nextEv.id),
                      onOpen: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EventDetailScreen(
                            appState: appState,
                            eventId: nextEv.id,
                          ),
                        ),
                      ),
                    )
                  else
                    EmptyStateCard(
                      icon: Icons.celebration_rounded,
                      title: 'No upcoming events yet',
                      message:
                          'Create your first festival or family function to start checklists, shopping lists, and budget tracking.',
                      actionLabel: 'Create First Event',
                      onAction: () => showEventFormSheet(context, appState),
                    ),

                  const SizedBox(height: 18),

                  // Quick-Access Action Strip
                  const FestiveSectionHeader(title: 'Quick Actions'),
                  const SizedBox(height: 10),
                  _QuickActionsRow(
                    onCreateEvent: () => showEventFormSheet(context, appState),
                    onTasks: () => onNavigate(AppDestination.tasks),
                    onBudget: () => onNavigate(AppDestination.budget),
                    onShopping: () => onNavigate(AppDestination.shopping),
                    onGuests: () => onNavigate(AppDestination.guests),
                    onFamily: () => onNavigate(AppDestination.family),
                  ),

                  const SizedBox(height: 20),

                  // Overview KPIs
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 680 ? 4 : 2;
                      final spacing = 12.0;
                      final cardW = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: [
                          SizedBox(
                            width: cardW,
                            child: KpiCard(
                              icon: Icons.celebration_rounded,
                              label: 'Events',
                              value: '${upcoming.length}',
                              subtitle: nextEv != null ? nextEv.countdownLabel : 'None planned',
                              accent: ThiruvilaColors.maroon,
                              onTap: () => onNavigate(AppDestination.events),
                            ),
                          ),
                          SizedBox(
                            width: cardW,
                            child: KpiCard(
                              icon: Icons.task_alt_rounded,
                              label: 'Tasks Done',
                              value: '${appState.totalCompletedTasks}/${appState.tasks.length}',
                              subtitle: '${appState.totalPendingTasks} pending',
                              accent: ThiruvilaColors.orange,
                              onTap: () => onNavigate(AppDestination.tasks),
                            ),
                          ),
                          SizedBox(
                            width: cardW,
                            child: KpiCard(
                              icon: Icons.account_balance_wallet_rounded,
                              label: 'Budget Left',
                              value: formatInr(totalBudget - totalSpent),
                              subtitle: 'of ${formatInr(totalBudget)}',
                              accent: (totalBudget - totalSpent) < 0
                                  ? ThiruvilaColors.crimson
                                  : ThiruvilaColors.goldDark,
                              onTap: () => onNavigate(AppDestination.budget),
                            ),
                          ),
                          SizedBox(
                            width: cardW,
                            child: KpiCard(
                              icon: Icons.people_alt_rounded,
                              label: 'Confirmed',
                              value: '${appState.totalConfirmedGuests}',
                              subtitle: '${appState.guests.length} guest groups',
                              accent: ThiruvilaColors.teal,
                              onTap: () => onNavigate(AppDestination.guests),
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 22),

                  // Upcoming Festivals & Family Functions
                  FestiveSectionHeader(
                    title: 'Upcoming Festivals & Functions',
                    actionLabel: 'View all',
                    onAction: () => onNavigate(AppDestination.events),
                  ),
                  const SizedBox(height: 10),
                  if (upcoming.isEmpty)
                    const Text('Tap "Create Event" above to add Pongal, Diwali, Weddings & more.')
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 900
                            ? 3
                            : constraints.maxWidth >= 580
                                ? 2
                                : 1;
                        final spacing = 12.0;
                        final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: upcoming.take(6).map((ev) {
                            return SizedBox(
                              width: w,
                              child: _UpcomingEventCard(
                                event: ev,
                                progress: appState.taskCompletionRateForEvent(ev.id),
                                spent: appState.totalSpentForEvent(ev.id),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => EventDetailScreen(
                                      appState: appState,
                                      eventId: ev.id,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),

                  const SizedBox(height: 22),

                  // Reminders & Family Snapshot side-by-side on wide screens
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _RemindersPreview(
                            alerts: smartAlerts,
                            onViewAll: onOpenNotifications,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _FamilyProgressPreview(
                            appState: appState,
                            onViewAll: () => onNavigate(AppDestination.family),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _RemindersPreview(
                      alerts: smartAlerts,
                      onViewAll: onOpenNotifications,
                    ),
                    const SizedBox(height: 20),
                    _FamilyProgressPreview(
                      appState: appState,
                      onViewAll: () => onNavigate(AppDestination.family),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showEventFormSheet(context, appState),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Event', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _HeroCountdownBanner extends StatelessWidget {
  final FestivalEvent event;
  final double taskProgress;
  final int completedTasks;
  final int totalTasks;
  final double spent;
  final VoidCallback onOpen;

  const _HeroCountdownBanner({
    required this.event,
    required this.taskProgress,
    required this.completedTasks,
    required this.totalTasks,
    required this.spent,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final days = event.daysRemaining;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          decoration: BoxDecoration(
            gradient: ThiruvilaColors.heroGradient,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: ThiruvilaColors.gold.withValues(alpha: 0.5), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: ThiruvilaColors.maroonDeep.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: CustomPaint(
            painter: KolamBackgroundPainter(
              color: ThiruvilaColors.goldBright.withValues(alpha: 0.14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: ThiruvilaColors.goldBright.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: ThiruvilaColors.goldBright.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(event.type.icon, size: 13, color: ThiruvilaColors.goldBright),
                              const SizedBox(width: 5),
                              Text(
                                'NEXT ${event.type.label.toUpperCase()}',
                                style: const TextStyle(
                                  color: ThiruvilaColors.goldBright,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          event.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 13, color: Color(0xFFF3DEC8)),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                '${formatShortDate(event.date)} • ${event.time}',
                                style: const TextStyle(color: Color(0xFFF3DEC8), fontSize: 12.5),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(Icons.place_rounded, size: 14, color: Color(0xFFF3DEC8)),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                event.location,
                                style: const TextStyle(color: Color(0xFFF3DEC8), fontSize: 12.5),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Readiness: $completedTasks/$totalTasks',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFFFFECCC),
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${(taskProgress * 100).round()}%',
                                        style: const TextStyle(
                                          color: ThiruvilaColors.goldBright,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: taskProgress,
                                      minHeight: 7,
                                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                                      valueColor: const AlwaysStoppedAnimation(
                                        ThiruvilaColors.goldBright,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Countdown Circle
                  Container(
                    width: 86,
                    height: 86,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: ThiruvilaColors.goldGradient,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.28),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          days <= 0 ? (days == 0 ? 'NOW' : '${days.abs()}') : '$days',
                          style: const TextStyle(
                            color: ThiruvilaColors.maroonDeep,
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          days == 0
                              ? 'TODAY'
                              : days == 1
                                  ? 'DAY LEFT'
                                  : days < 0
                                      ? 'DAYS AGO'
                                      : 'DAYS LEFT',
                          style: const TextStyle(
                            color: ThiruvilaColors.maroonDeep,
                            fontSize: 9.2,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  final VoidCallback onCreateEvent;
  final VoidCallback onTasks;
  final VoidCallback onBudget;
  final VoidCallback onShopping;
  final VoidCallback onGuests;
  final VoidCallback onFamily;

  const _QuickActionsRow({
    required this.onCreateEvent,
    required this.onTasks,
    required this.onBudget,
    required this.onShopping,
    required this.onGuests,
    required this.onFamily,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      ('Create\nEvent', Icons.add_circle_rounded, ThiruvilaColors.maroon, onCreateEvent),
      ('Manage\nTasks', Icons.checklist_rounded, ThiruvilaColors.orange, onTasks),
      ('Check\nBudget', Icons.pie_chart_rounded, ThiruvilaColors.goldDark, onBudget),
      ('Shopping\nList', Icons.shopping_bag_rounded, ThiruvilaColors.teal, onShopping),
      ('Guest\nList', Icons.people_alt_rounded, const Color(0xFF7B3F61), onGuests),
      ('Family\nTeam', Icons.family_restroom_rounded, ThiruvilaColors.leafGreen, onFamily),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 680 ? 6 : 3;
        final spacing = 10.0;
        final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: actions.map((a) {
            return SizedBox(
              width: w,
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: a.$4,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: a.$3.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(a.$2, color: a.$3, size: 22),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          a.$1,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11.8,
                            fontWeight: FontWeight.w700,
                            height: 1.18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _UpcomingEventCard extends StatelessWidget {
  final FestivalEvent event;
  final double progress;
  final double spent;
  final VoidCallback onTap;

  const _UpcomingEventCard({
    required this.event,
    required this.progress,
    required this.spent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final budgetPct = event.budget > 0 ? (spent / event.budget).clamp(0.0, 1.0) : 0.0;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: event.type.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(event.type.icon, color: event.type.accentColor, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.name,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${formatShortDate(event.date)} • ${event.time}',
                          style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  StatusPill(
                    label: event.countdownLabel,
                    color: event.daysRemaining <= 7 ? ThiruvilaColors.orange : event.type.accentColor,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Tasks ${(progress * 100).round()}%',
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    '${formatInr(spent)} / ${formatInr(event.budget)}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: spent > event.budget ? ThiruvilaColors.crimson : cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: cs.outlineVariant,
                  valueColor: AlwaysStoppedAnimation(event.type.accentColor),
                ),
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: budgetPct,
                  minHeight: 4,
                  backgroundColor: cs.outlineVariant,
                  valueColor: AlwaysStoppedAnimation(
                    spent > event.budget ? ThiruvilaColors.crimson : ThiruvilaColors.gold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RemindersPreview extends StatelessWidget {
  final List<AppNotification> alerts;
  final VoidCallback onViewAll;

  const _RemindersPreview({required this.alerts, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FestiveSectionHeader(
          title: 'Smart Reminders',
          actionLabel: 'Alerts',
          onAction: onViewAll,
        ),
        const SizedBox(height: 8),
        Card(
          child: alerts.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('All caught up! No urgent alerts right now.'),
                )
              : Column(
                  children: alerts.take(4).map((a) {
                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 17,
                        backgroundColor: a.kind.color.withValues(alpha: 0.14),
                        child: Icon(a.kind.icon, size: 17, color: a.kind.color),
                      ),
                      title: Text(
                        a.title,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      subtitle: Text(
                        a.body,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}

class _FamilyProgressPreview extends StatelessWidget {
  final AppState appState;
  final VoidCallback onViewAll;

  const _FamilyProgressPreview({required this.appState, required this.onViewAll});

  @override
  Widget build(BuildContext context) {
    final members = appState.familyMembers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FestiveSectionHeader(
          title: 'Family Progress',
          actionLabel: 'Manage',
          onAction: onViewAll,
        ),
        const SizedBox(height: 8),
        Card(
          child: members.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Add family members to assign festival responsibilities.'),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: members.take(5).map((m) {
                      final assigned = appState.tasksForMember(m.id);
                      final done = assigned.where((t) => t.isCompleted).length;
                      final pct = assigned.isEmpty ? 0.0 : done / assigned.length;
                      final color =
                          ThiruvilaColors.avatarPalette[m.colorIndex % ThiruvilaColors.avatarPalette.length];
                      return ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          radius: 17,
                          backgroundColor: color,
                          child: Text(
                            m.initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${m.name} (${m.relation})',
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '$done/${assigned.length}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: LinearProgressIndicator(
                              value: pct,
                              minHeight: 5.5,
                              backgroundColor: Theme.of(context).colorScheme.outlineVariant,
                              valueColor: AlwaysStoppedAnimation(color),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
        ),
      ],
    );
  }
}

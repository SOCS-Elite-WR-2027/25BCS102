import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/festive_decor.dart';

class NotificationsScreen extends StatelessWidget {
  final AppState appState;
  const NotificationsScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        final smartAlerts = appState.smartAlerts;
        final activity = appState.notifications;
        final reminders = [...appState.reminders]
          ..sort((a, b) => a.remindAt.compareTo(b.remindAt));

        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Reminders & Alerts'),
              actions: [
                if (appState.unreadNotificationCount > 0)
                  TextButton(
                    onPressed: () => appState.markAllNotificationsRead(),
                    child: const Text(
                      'Mark all read',
                      style: TextStyle(color: ThiruvilaColors.goldBright, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
              bottom: TabBar(
                indicatorColor: ThiruvilaColors.goldBright,
                indicatorWeight: 3,
                labelColor: ThiruvilaColors.goldBright,
                unselectedLabelColor: const Color(0xFFEBD2BC),
                tabs: [
                  Tab(text: 'Smart Alerts (${smartAlerts.length})'),
                  Tab(text: 'Activity (${activity.length})'),
                  Tab(text: 'Reminders (${reminders.length})'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                // Smart auto-generated alerts
                SingleChildScrollView(
                  child: ResponsiveBody(
                    child: smartAlerts.isEmpty
                        ? const EmptyStateCard(
                            icon: Icons.verified_rounded,
                            title: 'Everything is on track!',
                            message:
                                'No approaching deadlines, urgent tasks, or budget warnings right now.',
                          )
                        : Column(
                            children: smartAlerts
                                .map(
                                  (a) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Card(
                                      child: ListTile(
                                        contentPadding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 6),
                                        leading: CircleAvatar(
                                          backgroundColor: a.kind.color.withValues(alpha: 0.14),
                                          child: Icon(a.kind.icon, color: a.kind.color),
                                        ),
                                        title: Text(
                                          a.title,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w800, fontSize: 14.5),
                                        ),
                                        subtitle: Padding(
                                          padding: const EdgeInsets.only(top: 3),
                                          child: Text(a.body, style: const TextStyle(fontSize: 12.8)),
                                        ),
                                        trailing: StatusPill(
                                          label: a.kind.label,
                                          color: a.kind.color,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                  ),
                ),

                // Activity & task completion notifications
                SingleChildScrollView(
                  child: ResponsiveBody(
                    child: activity.isEmpty
                        ? const EmptyStateCard(
                            icon: Icons.notifications_none_rounded,
                            title: 'No notifications yet',
                            message:
                                'Task completion alerts and new event updates will appear here automatically.',
                          )
                        : Column(
                            children: activity
                                .map(
                                  (n) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Card(
                                      color: n.isRead
                                          ? null
                                          : Theme.of(context)
                                              .colorScheme
                                              .tertiaryContainer
                                              .withValues(alpha: 0.5),
                                      child: ListTile(
                                        onTap: () => appState.markNotificationRead(n.id),
                                        leading: CircleAvatar(
                                          backgroundColor: n.kind.color.withValues(alpha: 0.16),
                                          child: Icon(n.kind.icon, color: n.kind.color),
                                        ),
                                        title: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                n.title,
                                                style: TextStyle(
                                                  fontWeight: n.isRead
                                                      ? FontWeight.w600
                                                      : FontWeight.w800,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                            if (!n.isRead)
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: const BoxDecoration(
                                                  color: ThiruvilaColors.orange,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                        subtitle: Text(
                                          '${n.body}\n${formatShortDate(n.createdAt)}',
                                          style: const TextStyle(fontSize: 12.2, height: 1.35),
                                        ),
                                        isThreeLine: true,
                                        trailing: IconButton(
                                          icon: const Icon(Icons.close_rounded, size: 18),
                                          onPressed: () => appState.deleteNotification(n.id),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                  ),
                ),

                // Custom reminders
                SingleChildScrollView(
                  child: ResponsiveBody(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 86),
                    child: reminders.isEmpty
                        ? EmptyStateCard(
                            icon: Icons.alarm_add_rounded,
                            title: 'No custom reminders yet',
                            message:
                                'Set reminders for vendor calls, shopping trips, or pooja preparations.',
                            actionLabel: 'Add Reminder',
                            onAction: () => _showReminderSheet(context, appState),
                          )
                        : Column(
                            children: reminders.map((r) {
                              final ev = appState.eventById(r.eventId);
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Card(
                                  child: CheckboxListTile(
                                    value: r.isDone,
                                    activeColor: ThiruvilaColors.leafGreen,
                                    title: Text(
                                      r.title,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        decoration: r.isDone ? TextDecoration.lineThrough : null,
                                      ),
                                    ),
                                    subtitle: Text(
                                      [
                                        formatShortDate(r.remindAt),
                                        if (ev != null) ev.name,
                                        if (r.notes.isNotEmpty) r.notes,
                                      ].join(' • '),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    secondary: IconButton(
                                      icon: const Icon(Icons.delete_outline_rounded,
                                          color: ThiruvilaColors.crimson),
                                      onPressed: () => appState.deleteReminder(r.id),
                                    ),
                                    onChanged: (_) => appState.toggleReminderDone(r.id),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _showReminderSheet(context, appState),
              icon: const Icon(Icons.alarm_add_rounded),
              label: const Text('New Reminder', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showReminderSheet(BuildContext context, AppState appState) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    DateTime remindAt = DateTime.now().add(const Duration(days: 2));
    String? eventId = appState.upcomingEvents.isNotEmpty ? appState.upcomingEvents.first.id : null;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              bottom: MediaQuery.viewInsetsOf(ctx).bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Add Custom Reminder',
                      style:
                          Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Reminder Title',
                        hintText: 'e.g., Confirm catering final headcount',
                        prefixIcon: Icon(Icons.alarm_rounded),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Enter a reminder title' : null,
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: remindAt,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2040),
                        );
                        if (picked != null) setSheetState(() => remindAt = picked);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Remind Date',
                          prefixIcon: Icon(Icons.calendar_today_rounded),
                        ),
                        child: Text(formatShortDate(remindAt)),
                      ),
                    ),
                    if (appState.upcomingEvents.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        initialValue: eventId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Linked Event (optional)',
                          prefixIcon: Icon(Icons.celebration_rounded),
                        ),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('General')),
                          ...appState.upcomingEvents
                              .map((e) => DropdownMenuItem(value: e.id, child: Text(e.name))),
                        ],
                        onChanged: (v) => setSheetState(() => eventId = v),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: notesCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        icon: const Icon(Icons.add_alert_rounded),
                        label: const Text('Save Reminder'),
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          await appState.addReminder(
                            title: titleCtrl.text,
                            remindAt: remindAt,
                            notes: notesCtrl.text,
                            eventId: eventId,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

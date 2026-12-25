import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/festive_decor.dart';
import 'app_shell.dart';
import 'event_detail_screen.dart';

class EventsScreen extends StatefulWidget {
  final AppState appState;
  final void Function(AppDestination, {String? eventId}) onNavigate;

  const EventsScreen({
    super.key,
    required this.appState,
    required this.onNavigate,
  });

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  EventType? _selectedType;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final all = widget.appState.upcomingEvents;
    final filtered = all.where((e) {
      if (_selectedType != null && e.type != _selectedType) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        return e.name.toLowerCase().contains(q) ||
            e.location.toLowerCase().contains(q) ||
            e.type.label.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Festivals & Functions'),
        actions: [
          IconButton(
            tooltip: 'Create Event',
            onPressed: () => showEventFormSheet(context, widget.appState),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          const ThoranamBorder(height: 14),
          Expanded(
            child: SingleChildScrollView(
              child: ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search Pongal, Diwali, Weddings, locations...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                      onChanged: (v) => setState(() => _query = v.trim()),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: const Text('All Types'),
                              selected: _selectedType == null,
                              onSelected: (_) => setState(() => _selectedType = null),
                            ),
                          ),
                          ...EventType.values.map(
                            (t) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                avatar: Icon(t.icon, size: 16, color: _selectedType == t ? Colors.white : t.accentColor),
                                label: Text(t.label),
                                selected: _selectedType == t,
                                onSelected: (_) => setState(
                                  () => _selectedType = _selectedType == t ? null : t,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (filtered.isEmpty)
                      EmptyStateCard(
                        icon: Icons.event_busy_rounded,
                        title: 'No matching events',
                        message: 'Create a new festival or family function to start organizing.',
                        actionLabel: 'Create Event',
                        onAction: () => showEventFormSheet(context, widget.appState),
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 900 ? 2 : 1;
                          final spacing = 14.0;
                          final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: filtered.map((ev) {
                              return SizedBox(
                                width: w,
                                child: _EventManageCard(
                                  event: ev,
                                  appState: widget.appState,
                                  onOpen: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => EventDetailScreen(
                                        appState: widget.appState,
                                        eventId: ev.id,
                                      ),
                                    ),
                                  ),
                                  onEdit: () => showEventFormSheet(
                                    context,
                                    widget.appState,
                                    existing: ev,
                                  ),
                                  onDelete: () async {
                                    final ok = await confirmDeleteDialog(
                                      context,
                                      title: 'Delete Event?',
                                      message:
                                          'Delete "${ev.name}" along with its tasks, shopping list, expenses, and guest list?',
                                    );
                                    if (ok) await widget.appState.deleteEvent(ev.id);
                                  },
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showEventFormSheet(context, widget.appState),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Event', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _EventManageCard extends StatelessWidget {
  final FestivalEvent event;
  final AppState appState;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EventManageCard({
    required this.event,
    required this.appState,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final evTasks = appState.tasksForEvent(event.id);
    final doneTasks = evTasks.where((t) => t.isCompleted).length;
    final progress = evTasks.isEmpty ? 0.0 : doneTasks / evTasks.length;
    final spent = appState.totalSpentForEvent(event.id);
    final confirmed = appState.confirmedGuestsForEvent(event.id);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 5,
              color: event.type.accentColor,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: event.type.accentColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(event.type.icon, color: event.type.accentColor, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.name,
                              style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              event.type.label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: event.type.accentColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StatusPill(
                        label: event.countdownLabel,
                        color: event.daysRemaining <= 7 ? ThiruvilaColors.orange : event.type.accentColor,
                      ),
                      PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'edit') onEdit();
                          if (v == 'delete') onDelete();
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit Event')),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete Event', style: TextStyle(color: ThiruvilaColors.crimson)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_rounded, size: 14, color: cs.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Text(
                        '${formatShortDate(event.date)}  •  ${event.time}',
                        style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.place_rounded, size: 15, color: cs.onSurfaceVariant),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          event.location,
                          style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (event.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      event.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, height: 1.4),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      StatusPill(
                        label: '$doneTasks/${evTasks.length} tasks',
                        color: ThiruvilaColors.orange,
                        icon: Icons.checklist_rounded,
                      ),
                      StatusPill(
                        label: '${formatInr(spent)} / ${formatInr(event.budget)}',
                        color: spent > event.budget ? ThiruvilaColors.crimson : ThiruvilaColors.goldDark,
                        icon: Icons.account_balance_wallet_rounded,
                      ),
                      StatusPill(
                        label: '$confirmed guests',
                        color: ThiruvilaColors.teal,
                        icon: Icons.people_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: cs.outlineVariant,
                      valueColor: AlwaysStoppedAnimation(event.type.accentColor),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable modal sheet to create or edit a festival / family function.
Future<void> showEventFormSheet(
  BuildContext context,
  AppState appState, {
  FestivalEvent? existing,
}) async {
  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final timeCtrl = TextEditingController(text: existing?.time ?? '07:30 AM');
  final locCtrl = TextEditingController(text: existing?.location ?? '');
  final descCtrl = TextEditingController(text: existing?.description ?? '');
  final budgetCtrl = TextEditingController(
    text: existing != null ? existing.budget.toStringAsFixed(0) : '25000',
  );
  EventType type = existing?.type ?? EventType.pongal;
  DateTime selectedDate = existing?.date ?? DateTime.now().add(const Duration(days: 14));
  bool generateChecklist = existing == null;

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
                    existing == null ? 'Create Festival / Function' : 'Edit Event',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<EventType>(
                    initialValue: type,
                    decoration: const InputDecoration(
                      labelText: 'Event Category',
                      prefixIcon: Icon(Icons.category_rounded),
                    ),
                    items: EventType.values
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Row(
                              children: [
                                Icon(t.icon, size: 18, color: t.accentColor),
                                const SizedBox(width: 10),
                                Text(t.label),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      setSheetState(() {
                        type = v;
                        if (existing == null && nameCtrl.text.trim().isEmpty) {
                          nameCtrl.text = v.label;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Event Name',
                      hintText: 'e.g., Thai Pongal 2027',
                      prefixIcon: Icon(Icons.celebration_rounded),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter an event name' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: selectedDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2040),
                            );
                            if (picked != null) {
                              setSheetState(() => selectedDate = picked);
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Event Date',
                              prefixIcon: Icon(Icons.calendar_today_rounded),
                            ),
                            child: Text(formatShortDate(selectedDate)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: timeCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Time',
                            hintText: '07:30 AM',
                            prefixIcon: Icon(Icons.schedule_rounded),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: locCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Location / Venue',
                      hintText: 'e.g., Family Home Courtyard',
                      prefixIcon: Icon(Icons.place_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: budgetCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Total Budget (₹)',
                      prefixIcon: Icon(Icons.currency_rupee_rounded),
                    ),
                    validator: (v) {
                      final parsed = double.tryParse((v ?? '').trim());
                      if (parsed == null || parsed < 0) return 'Enter a valid amount';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Event Description',
                      hintText: 'Rituals, theme, special arrangements...',
                      prefixIcon: Icon(Icons.notes_rounded),
                      alignLabelWithHint: true,
                    ),
                  ),
                  if (existing == null) ...[
                    const SizedBox(height: 6),
                    SwitchListTile(
                      value: generateChecklist,
                      onChanged: (v) => setSheetState(() => generateChecklist = v),
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Auto-create 7-category starter checklist',
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Cleaning, shopping, decorations, sweets, guests, rituals & event day.',
                        style: TextStyle(fontSize: 11.5),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      icon: Icon(existing == null ? Icons.add_rounded : Icons.save_rounded),
                      label: Text(existing == null ? 'Create Event' : 'Save Changes'),
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        final budget = double.tryParse(budgetCtrl.text.trim()) ?? 0;
                        if (existing == null) {
                          await appState.addEvent(
                            name: nameCtrl.text,
                            type: type,
                            date: selectedDate,
                            time: timeCtrl.text,
                            location: locCtrl.text,
                            description: descCtrl.text,
                            budget: budget,
                            generateStarterTasks: generateChecklist,
                          );
                        } else {
                          await appState.updateEvent(
                            existing.copyWith(
                              name: nameCtrl.text.trim(),
                              type: type,
                              date: selectedDate,
                              time: timeCtrl.text.trim(),
                              location: locCtrl.text.trim(),
                              description: descCtrl.text.trim(),
                              budget: budget,
                            ),
                          );
                        }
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

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/festive_decor.dart';

class TasksScreen extends StatefulWidget {
  final AppState appState;
  final String? initialEventId;
  final bool embedded;

  const TasksScreen({
    super.key,
    required this.appState,
    this.initialEventId,
    this.embedded = false,
  });

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String? _eventFilter;
  TaskCategory? _categoryFilter;
  String? _memberFilter;
  int _statusFilter = 0; // 0 = All, 1 = Pending, 2 = Completed

  @override
  void initState() {
    super.initState();
    _eventFilter = widget.initialEventId;
  }

  @override
  Widget build(BuildContext context) {
    final events = widget.appState.upcomingEvents;
    if (_eventFilter != null && widget.appState.eventById(_eventFilter) == null) {
      _eventFilter = null;
    }

    final filtered = widget.appState.tasks.where((t) {
      if (_eventFilter != null && t.eventId != _eventFilter) return false;
      if (_categoryFilter != null && t.category != _categoryFilter) return false;
      if (_memberFilter != null && t.assignedMemberId != _memberFilter) return false;
      if (_statusFilter == 1 && t.isCompleted) return false;
      if (_statusFilter == 2 && !t.isCompleted) return false;
      return true;
    }).toList();

    // Sort: incomplete high-priority first, then due date
    filtered.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      if (a.priority.index != b.priority.index) return a.priority.index.compareTo(b.priority.index);
      if (a.dueDate != null && b.dueDate != null) return a.dueDate!.compareTo(b.dueDate!);
      return 0;
    });

    final baseTasks = _eventFilter != null
        ? widget.appState.tasksForEvent(_eventFilter!)
        : widget.appState.tasks;
    final doneCount = baseTasks.where((t) => t.isCompleted).length;
    final pct = baseTasks.isEmpty ? 0.0 : doneCount / baseTasks.length;

    // Group tasks by category for structured 7-category checklists
    final grouped = <TaskCategory, List<TaskItem>>{};
    for (final cat in TaskCategory.values) {
      final list = filtered.where((t) => t.category == cat).toList();
      if (list.isNotEmpty) grouped[cat] = list;
    }

    final content = SingleChildScrollView(
      child: ResponsiveBody(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 86),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Overall completion progress banner
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.checklist_rounded, color: ThiruvilaColors.maroon),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Checklist Progress: $doneCount of ${baseTasks.length} completed',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                          ),
                        ),
                        StatusPill(
                          label: '${(pct * 100).round()}%',
                          color: pct >= 1 ? ThiruvilaColors.leafGreen : ThiruvilaColors.orange,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: pct,
                        minHeight: 8,
                        backgroundColor: Theme.of(context).colorScheme.outlineVariant,
                        valueColor: AlwaysStoppedAnimation(
                          pct >= 1 ? ThiruvilaColors.leafGreen : ThiruvilaColors.maroon,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Filter controls
            if (!widget.embedded && events.isNotEmpty) ...[
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: _eventFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Event',
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('All Events')),
                        ...events.map(
                          (e) => DropdownMenuItem(
                            value: e.id,
                            child: Text(e.name, overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _eventFilter = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: _memberFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Assigned To',
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Everyone')),
                        ...widget.appState.familyMembers.map(
                          (m) => DropdownMenuItem(
                            value: m.id,
                            child: Text('${m.name} (${m.relation})', overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ],
                      onChanged: (v) => setState(() => _memberFilter = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],

            // Status filter
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final pair in [(0, 'All'), (1, 'Pending'), (2, 'Completed')])
                  ChoiceChip(
                    label: Text(pair.$2),
                    selected: _statusFilter == pair.$1,
                    onSelected: (_) => setState(() => _statusFilter = pair.$1),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // 7 Checklist category chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('All 7 Checklists'),
                      selected: _categoryFilter == null,
                      onSelected: (_) => setState(() => _categoryFilter = null),
                    ),
                  ),
                  ...TaskCategory.values.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: Icon(
                          c.icon,
                          size: 16,
                          color: _categoryFilter == c ? Colors.white : c.color,
                        ),
                        label: Text(c.label),
                        selected: _categoryFilter == c,
                        selectedColor: c.color,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          color: _categoryFilter == c ? Colors.white : null,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.2,
                        ),
                        onSelected: (_) => setState(
                          () => _categoryFilter = _categoryFilter == c ? null : c,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            if (filtered.isEmpty)
              EmptyStateCard(
                icon: Icons.task_alt_rounded,
                title: 'No tasks match your filter',
                message: 'Add a task to any of the 7 festival checklists and assign it to a family member.',
                actionLabel: events.isEmpty ? null : 'Add Task',
                onAction: events.isEmpty
                    ? null
                    : () => showTaskFormSheet(
                          context,
                          widget.appState,
                          defaultEventId: _eventFilter ?? events.first.id,
                          defaultCategory: _categoryFilter,
                        ),
              )
            else
              ...grouped.entries.map((entry) {
                final cat = entry.key;
                final list = entry.value;
                final catDone = list.where((t) => t.isCompleted).length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          color: cat.color.withValues(alpha: 0.11),
                          child: Row(
                            children: [
                              Icon(cat.icon, size: 19, color: cat.color),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  cat.label,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: cat.color,
                                  ),
                                ),
                              ),
                              Text(
                                '$catDone/${list.length} done',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: cat.color,
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.add_circle_outline_rounded, size: 20, color: cat.color),
                                tooltip: 'Add to ${cat.label}',
                                visualDensity: VisualDensity.compact,
                                onPressed: events.isEmpty
                                    ? null
                                    : () => showTaskFormSheet(
                                          context,
                                          widget.appState,
                                          defaultEventId: _eventFilter ?? events.first.id,
                                          defaultCategory: cat,
                                        ),
                              ),
                            ],
                          ),
                        ),
                        ...list.map((task) {
                          final member = widget.appState.memberById(task.assignedMemberId);
                          final event = widget.appState.eventById(task.eventId);
                          return _TaskRow(
                            task: task,
                            member: member,
                            eventName: widget.embedded || _eventFilter != null ? null : event?.name,
                            onToggle: () async {
                              final msg = await widget.appState.toggleTaskCompletion(task.id);
                              if (msg != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Row(
                                      children: [
                                        const Icon(Icons.notifications_active_rounded,
                                            color: ThiruvilaColors.goldBright, size: 18),
                                        const SizedBox(width: 8),
                                        Expanded(child: Text(msg)),
                                      ],
                                    ),
                                  ),
                                );
                              }
                            },
                            onEdit: () => showTaskFormSheet(
                              context,
                              widget.appState,
                              existing: task,
                            ),
                            onDelete: () async {
                              final ok = await confirmDeleteDialog(
                                context,
                                title: 'Delete Task?',
                                message: 'Remove "${task.title}" from the checklist?',
                              );
                              if (ok) await widget.appState.deleteTask(task.id);
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );

    if (widget.embedded) {
      return Scaffold(
        body: content,
        floatingActionButton: events.isEmpty
            ? null
            : FloatingActionButton.extended(
                onPressed: () => showTaskFormSheet(
                  context,
                  widget.appState,
                  defaultEventId: _eventFilter ?? events.first.id,
                  defaultCategory: _categoryFilter,
                ),
                icon: const Icon(Icons.add_task_rounded),
                label: const Text('Add Task', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Task Checklists')),
      body: Column(
        children: [
          const ThoranamBorder(height: 14),
          Expanded(child: content),
        ],
      ),
      floatingActionButton: events.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => showTaskFormSheet(
                context,
                widget.appState,
                defaultEventId: _eventFilter ?? events.first.id,
                defaultCategory: _categoryFilter,
              ),
              icon: const Icon(Icons.add_task_rounded),
              label: const Text('Add Task', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  final TaskItem task;
  final FamilyMember? member;
  final String? eventName;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TaskRow({
    required this.task,
    required this.member,
    required this.eventName,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        const Divider(height: 1),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          leading: Checkbox(
            value: task.isCompleted,
            activeColor: ThiruvilaColors.leafGreen,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            onChanged: (_) => onToggle(),
          ),
          title: Text(
            task.title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              color: task.isCompleted ? cs.onSurfaceVariant : null,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusPill(label: task.priority.label, color: task.priority.color),
                if (member != null)
                  StatusPill(
                    label: '${member!.name.split(' ').first} (${member!.relation})',
                    color: ThiruvilaColors.teal,
                    icon: Icons.person_rounded,
                  ),
                if (eventName != null)
                  Text(
                    eventName!,
                    style: TextStyle(fontSize: 11.2, color: cs.onSurfaceVariant, fontWeight: FontWeight.w600),
                  ),
                if (task.dueDate != null)
                  Text(
                    'Due ${formatDayMonth(task.dueDate!)}',
                    style: TextStyle(fontSize: 11.2, color: cs.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'edit') onEdit();
              if (v == 'delete') onDelete();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit Task')),
              PopupMenuItem(
                value: 'delete',
                child: Text('Delete', style: TextStyle(color: ThiruvilaColors.crimson)),
              ),
            ],
          ),
          onTap: onEdit,
        ),
      ],
    );
  }
}

Future<void> showTaskFormSheet(
  BuildContext context,
  AppState appState, {
  TaskItem? existing,
  String? defaultEventId,
  TaskCategory? defaultCategory,
  String? defaultMemberId,
}) async {
  final events = appState.upcomingEvents;
  if (events.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Create an event first before adding tasks.')),
    );
    return;
  }

  final formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController(text: existing?.title ?? '');
  final notesCtrl = TextEditingController(text: existing?.notes ?? '');
  String eventId = existing?.eventId ?? defaultEventId ?? events.first.id;
  if (appState.eventById(eventId) == null) eventId = events.first.id;
  TaskCategory category = existing?.category ?? defaultCategory ?? TaskCategory.houseCleaning;
  TaskPriority priority = existing?.priority ?? TaskPriority.medium;
  String? assigneeId = existing?.assignedMemberId ?? defaultMemberId;
  DateTime? dueDate = existing?.dueDate ?? appState.eventById(eventId)?.date;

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
                    existing == null ? 'Add Checklist Task' : 'Edit Task',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Task Title',
                      hintText: 'e.g., Prepare Sakkarai Pongal',
                      prefixIcon: Icon(Icons.task_alt_rounded),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a task title' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: eventId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Festival / Function',
                      prefixIcon: Icon(Icons.celebration_rounded),
                    ),
                    items: events
                        .map((e) => DropdownMenuItem(value: e.id, child: Text(e.name)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setSheetState(() => eventId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<TaskCategory>(
                    initialValue: category,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Checklist Category',
                      prefixIcon: Icon(Icons.category_rounded),
                    ),
                    items: TaskCategory.values
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Row(
                              children: [
                                Icon(c.icon, size: 17, color: c.color),
                                const SizedBox(width: 8),
                                Text(c.label),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setSheetState(() => category = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<TaskPriority>(
                          initialValue: priority,
                          decoration: const InputDecoration(labelText: 'Priority'),
                          items: TaskPriority.values
                              .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setSheetState(() => priority = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: dueDate ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2040),
                            );
                            if (picked != null) setSheetState(() => dueDate = picked);
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(labelText: 'Due Date'),
                            child: Text(dueDate != null ? formatDayMonth(dueDate!) : 'Pick date'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: assigneeId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Assign to Family Member',
                      prefixIcon: Icon(Icons.person_add_alt_1_rounded),
                    ),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Unassigned')),
                      ...appState.familyMembers.map(
                        (m) => DropdownMenuItem(
                          value: m.id,
                          child: Text('${m.name} (${m.relation})'),
                        ),
                      ),
                    ],
                    onChanged: (v) => setSheetState(() => assigneeId = v),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      icon: Icon(existing == null ? Icons.add_rounded : Icons.save_rounded),
                      label: Text(existing == null ? 'Add Task' : 'Save Changes'),
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        if (existing == null) {
                          await appState.addTask(
                            eventId: eventId,
                            title: titleCtrl.text,
                            category: category,
                            priority: priority,
                            assignedMemberId: assigneeId,
                            notes: notesCtrl.text,
                            dueDate: dueDate,
                          );
                        } else {
                          await appState.updateTask(
                            existing.copyWith(
                              eventId: eventId,
                              title: titleCtrl.text.trim(),
                              category: category,
                              priority: priority,
                              assignedMemberId: assigneeId,
                              clearAssignee: assigneeId == null,
                              notes: notesCtrl.text.trim(),
                              dueDate: dueDate,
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

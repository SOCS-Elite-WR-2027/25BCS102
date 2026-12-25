import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/festive_decor.dart';
import 'tasks_screen.dart';

class FamilyScreen extends StatelessWidget {
  final AppState appState;
  const FamilyScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final members = appState.familyMembers;
    final totalAssigned = appState.tasks.where((t) => t.assignedMemberId != null).length;
    final totalUnassigned = appState.tasks.length - totalAssigned;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family Task Assignments'),
        actions: [
          IconButton(
            tooltip: 'Add Family Member',
            onPressed: () => _showMemberSheet(context, appState),
            icon: const Icon(Icons.person_add_alt_1_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          const ThoranamBorder(height: 14),
          Expanded(
            child: SingleChildScrollView(
              child: ResponsiveBody(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 86),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 600 ? 3 : 2;
                        const spacing = 12.0;
                        final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            SizedBox(
                              width: w,
                              child: KpiCard(
                                icon: Icons.family_restroom_rounded,
                                label: 'Members',
                                value: '${members.length}',
                                subtitle: 'Household team',
                                accent: ThiruvilaColors.maroon,
                              ),
                            ),
                            SizedBox(
                              width: w,
                              child: KpiCard(
                                icon: Icons.assignment_ind_rounded,
                                label: 'Assigned Tasks',
                                value: '$totalAssigned',
                                subtitle: '$totalUnassigned unassigned',
                                accent: ThiruvilaColors.orange,
                              ),
                            ),
                            if (cols == 3)
                              SizedBox(
                                width: w,
                                child: KpiCard(
                                  icon: Icons.verified_rounded,
                                  label: 'Completed',
                                  value: '${appState.totalCompletedTasks}',
                                  subtitle: 'of ${appState.tasks.length} total',
                                  accent: ThiruvilaColors.leafGreen,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    const FestiveSectionHeader(title: 'Household Members & Progress'),
                    const SizedBox(height: 10),
                    if (members.isEmpty)
                      EmptyStateCard(
                        icon: Icons.family_restroom_rounded,
                        title: 'No family members yet',
                        message:
                            'Add Amma, Appa, siblings, or relatives to share responsibilities evenly.',
                        actionLabel: 'Add Family Member',
                        onAction: () => _showMemberSheet(context, appState),
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 820 ? 2 : 1;
                          const spacing = 12.0;
                          final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: members.map((m) {
                              final assigned = appState.tasksForMember(m.id);
                              final done = assigned.where((t) => t.isCompleted).length;
                              final pct = assigned.isEmpty ? 0.0 : done / assigned.length;
                              final color = ThiruvilaColors
                                  .avatarPalette[m.colorIndex % ThiruvilaColors.avatarPalette.length];
                              return SizedBox(
                                width: w,
                                child: Card(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(18),
                                    onTap: () => _showMemberTasksSheet(context, appState, m),
                                    child: Padding(
                                      padding: const EdgeInsets.all(15),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 24,
                                                backgroundColor: color,
                                                child: Text(
                                                  m.initials,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      m.name,
                                                      style: const TextStyle(
                                                        fontWeight: FontWeight.w800,
                                                        fontSize: 15.5,
                                                      ),
                                                    ),
                                                    Text(
                                                      m.phone.isEmpty
                                                          ? m.relation
                                                          : '${m.relation} • ${m.phone}',
                                                      style: TextStyle(
                                                        fontSize: 12.2,
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              PopupMenuButton<String>(
                                                onSelected: (v) async {
                                                  if (v == 'assign') {
                                                    showTaskFormSheet(
                                                      context,
                                                      appState,
                                                      defaultMemberId: m.id,
                                                    );
                                                  } else if (v == 'edit') {
                                                    _showMemberSheet(context, appState, existing: m);
                                                  } else if (v == 'delete') {
                                                    final ok = await confirmDeleteDialog(
                                                      context,
                                                      title: 'Remove Family Member?',
                                                      message:
                                                          'Remove ${m.name}? Their tasks will become unassigned.',
                                                    );
                                                    if (ok) {
                                                      await appState.deleteFamilyMember(m.id);
                                                    }
                                                  }
                                                },
                                                itemBuilder: (_) => const [
                                                  PopupMenuItem(
                                                      value: 'assign', child: Text('Assign New Task')),
                                                  PopupMenuItem(
                                                      value: 'edit', child: Text('Edit Details')),
                                                  PopupMenuItem(
                                                    value: 'delete',
                                                    child: Text('Remove',
                                                        style: TextStyle(
                                                            color: ThiruvilaColors.crimson)),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 14),
                                          Row(
                                            children: [
                                              StatusPill(
                                                label: '${assigned.length} Assigned',
                                                color: ThiruvilaColors.orange,
                                              ),
                                              const SizedBox(width: 8),
                                              StatusPill(
                                                label: '$done Done',
                                                color: ThiruvilaColors.leafGreen,
                                              ),
                                              const Spacer(),
                                              Text(
                                                '${(pct * 100).round()}%',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 13.5,
                                                  color: color,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(6),
                                            child: LinearProgressIndicator(
                                              value: pct,
                                              minHeight: 7,
                                              backgroundColor:
                                                  Theme.of(context).colorScheme.outlineVariant,
                                              valueColor: AlwaysStoppedAnimation(color),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Tap to view & complete tasks',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                              TextButton.icon(
                                                style: TextButton.styleFrom(
                                                  visualDensity: VisualDensity.compact,
                                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                                ),
                                                onPressed: () => showTaskFormSheet(
                                                  context,
                                                  appState,
                                                  defaultMemberId: m.id,
                                                ),
                                                icon: const Icon(Icons.add_task_rounded, size: 16),
                                                label: const Text('Assign'),
                                              ),
                                            ],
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
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showMemberSheet(context, appState),
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Add Member', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  void _showMemberTasksSheet(BuildContext context, AppState appState, FamilyMember member) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => AnimatedBuilder(
        animation: appState,
        builder: (ctx, _) {
          final tasks = appState.tasksForMember(member.id);
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.65,
            maxChildSize: 0.9,
            builder: (ctx, controller) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member.name,
                              style: Theme.of(ctx)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '${member.relation} • ${tasks.where((t) => t.isCompleted).length}/${tasks.length} completed',
                              style: TextStyle(
                                color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => showTaskFormSheet(
                          ctx,
                          appState,
                          defaultMemberId: member.id,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Assign'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  Expanded(
                    child: tasks.isEmpty
                        ? const Center(child: Text('No tasks assigned yet.'))
                        : ListView.builder(
                            controller: controller,
                            itemCount: tasks.length,
                            itemBuilder: (_, i) {
                              final t = tasks[i];
                              final ev = appState.eventById(t.eventId);
                              return CheckboxListTile(
                                value: t.isCompleted,
                                activeColor: ThiruvilaColors.leafGreen,
                                title: Text(
                                  t.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    decoration:
                                        t.isCompleted ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                                subtitle: Text(
                                  '${t.category.label}${ev != null ? ' • ${ev.name}' : ''}',
                                ),
                                onChanged: (_) async {
                                  final msg = await appState.toggleTaskCompletion(t.id);
                                  if (msg != null && context.mounted) {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(SnackBar(content: Text(msg)));
                                  }
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showMemberSheet(
    BuildContext context,
    AppState appState, {
    FamilyMember? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final relCtrl = TextEditingController(text: existing?.relation ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final quickRelations = ['Amma', 'Appa', 'Akka', 'Anna', 'Thambi', 'Thangachi', 'Patti', 'Thatha', 'Cousin'];

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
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
                  existing == null ? 'Add Family Member' : 'Edit Family Member',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Member Name',
                    prefixIcon: Icon(Icons.person_rounded),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: relCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Relation / Role',
                    hintText: 'e.g., Amma, Appa, Akka, Patti',
                    prefixIcon: Icon(Icons.favorite_outline_rounded),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: quickRelations
                      .map(
                        (r) => ActionChip(
                          label: Text(r, style: const TextStyle(fontSize: 12)),
                          onPressed: () => relCtrl.text = r,
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number (optional)',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    icon: Icon(existing == null ? Icons.person_add_rounded : Icons.save_rounded),
                    label: Text(existing == null ? 'Add Family Member' : 'Save Changes'),
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      if (existing == null) {
                        await appState.addFamilyMember(
                          name: nameCtrl.text,
                          relation: relCtrl.text,
                          phone: phoneCtrl.text,
                        );
                      } else {
                        await appState.updateFamilyMember(
                          existing.copyWith(
                            name: nameCtrl.text.trim(),
                            relation: relCtrl.text.trim(),
                            phone: phoneCtrl.text.trim(),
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
      ),
    );
  }
}

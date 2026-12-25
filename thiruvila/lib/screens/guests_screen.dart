import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/festive_decor.dart';

class GuestsScreen extends StatefulWidget {
  final AppState appState;
  final String? initialEventId;
  final bool embedded;

  const GuestsScreen({
    super.key,
    required this.appState,
    this.initialEventId,
    this.embedded = false,
  });

  @override
  State<GuestsScreen> createState() => _GuestsScreenState();
}

class _GuestsScreenState extends State<GuestsScreen> {
  String? _eventFilter;
  RsvpStatus? _statusFilter;
  String _query = '';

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

    final scoped = _eventFilter != null
        ? widget.appState.guestsForEvent(_eventFilter!)
        : widget.appState.guests;
    final filtered = scoped.where((g) {
      if (_statusFilter != null && g.status != _statusFilter) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        return g.name.toLowerCase().contains(q) ||
            g.phone.toLowerCase().contains(q) ||
            g.arrangements.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    final confirmedHeads = scoped
        .where((g) => g.status == RsvpStatus.confirmed)
        .fold(0, (s, g) => s + g.headcount);
    final totalExpectedHeads = scoped
        .where((g) => g.status != RsvpStatus.declined)
        .fold(0, (s, g) => s + g.headcount);
    final invitedCount = scoped.where((g) => g.status == RsvpStatus.invited).length;
    final pendingCount = scoped.where((g) => g.status == RsvpStatus.pending).length;

    final body = SingleChildScrollView(
      child: ResponsiveBody(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 86),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                        icon: Icons.check_circle_rounded,
                        label: 'Confirmed',
                        value: '$confirmedHeads',
                        subtitle: 'Guests attending',
                        accent: ThiruvilaColors.leafGreen,
                      ),
                    ),
                    SizedBox(
                      width: w,
                      child: KpiCard(
                        icon: Icons.groups_rounded,
                        label: 'Expected Heads',
                        value: '$totalExpectedHeads',
                        subtitle: '${scoped.length} guest groups',
                        accent: ThiruvilaColors.maroon,
                      ),
                    ),
                    SizedBox(
                      width: w,
                      child: KpiCard(
                        icon: Icons.mark_email_read_rounded,
                        label: 'Invited',
                        value: '$invitedCount',
                        subtitle: 'Awaiting RSVP',
                        accent: ThiruvilaColors.teal,
                      ),
                    ),
                    SizedBox(
                      width: w,
                      child: KpiCard(
                        icon: Icons.hourglass_empty_rounded,
                        label: 'Pending',
                        value: '$pendingCount',
                        subtitle: 'Yet to invite',
                        accent: ThiruvilaColors.goldDark,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),

            if (!widget.embedded && events.isNotEmpty) ...[
              DropdownButtonFormField<String?>(
                initialValue: _eventFilter,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Filter by Event',
                  prefixIcon: Icon(Icons.celebration_rounded),
                ),
                items: [
                  const DropdownMenuItem(value: null, child: Text('All Events')),
                  ...events.map((e) => DropdownMenuItem(value: e.id, child: Text(e.name))),
                ],
                onChanged: (v) => setState(() => _eventFilter = v),
              ),
              const SizedBox(height: 10),
            ],

            TextField(
              decoration: const InputDecoration(
                hintText: 'Search guest name, phone, or dietary/room notes...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
            const SizedBox(height: 10),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All Statuses'),
                      selected: _statusFilter == null,
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                  ),
                  ...RsvpStatus.values.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        avatar: Icon(s.icon, size: 16, color: _statusFilter == s ? Colors.white : s.color),
                        label: Text(s.label),
                        selected: _statusFilter == s,
                        onSelected: (_) =>
                            setState(() => _statusFilter = _statusFilter == s ? null : s),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            if (filtered.isEmpty)
              EmptyStateCard(
                icon: Icons.people_outline_rounded,
                title: 'No guests found',
                message: 'Add relatives, friends, and neighbours with RSVP status and special arrangements.',
                actionLabel: events.isEmpty ? null : 'Add Guest',
                onAction: events.isEmpty
                    ? null
                    : () => _showGuestSheet(
                          context,
                          widget.appState,
                          defaultEventId: _eventFilter ?? events.first.id,
                        ),
              )
            else
              ...filtered.map((guest) {
                final ev = widget.appState.eventById(guest.eventId);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: guest.status.color.withValues(alpha: 0.16),
                                child: Text(
                                  '${guest.headcount}',
                                  style: TextStyle(
                                    color: guest.status.color,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      guest.name,
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                    ),
                                    Text(
                                      [
                                        '${guest.headcount} guest${guest.headcount > 1 ? 's' : ''}',
                                        if (guest.phone.isNotEmpty) guest.phone,
                                        if (!widget.embedded && _eventFilter == null && ev != null) ev.name,
                                      ].join(' • '),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (v) async {
                                  if (v == 'edit') {
                                    _showGuestSheet(context, widget.appState, existing: guest);
                                  } else if (v == 'delete') {
                                    final ok = await confirmDeleteDialog(
                                      context,
                                      title: 'Remove Guest?',
                                      message: 'Remove "${guest.name}" from the guest list?',
                                    );
                                    if (ok) await widget.appState.deleteGuest(guest.id);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(value: 'edit', child: Text('Edit Details')),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete',
                                        style: TextStyle(color: ThiruvilaColors.crimson)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (guest.arrangements.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.room_service_rounded,
                                    size: 15,
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      guest.arrangements,
                                      style: const TextStyle(fontSize: 12.2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          // Quick one-tap RSVP status switcher
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: RsvpStatus.values.map((s) {
                              final selected = guest.status == s;
                              return InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () => widget.appState.updateGuest(guest.copyWith(status: s)),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: selected ? s.color : s.color.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: selected ? s.color : s.color.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(s.icon, size: 13, color: selected ? Colors.white : s.color),
                                      const SizedBox(width: 4),
                                      Text(
                                        s.label,
                                        style: TextStyle(
                                          fontSize: 11.2,
                                          fontWeight: FontWeight.w700,
                                          color: selected ? Colors.white : s.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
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
        body: body,
        floatingActionButton: events.isEmpty
            ? null
            : FloatingActionButton.extended(
                onPressed: () => _showGuestSheet(
                  context,
                  widget.appState,
                  defaultEventId: _eventFilter ?? events.first.id,
                ),
                icon: const Icon(Icons.person_add_rounded),
                label: const Text('Add Guest', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Guest Management')),
      body: Column(
        children: [
          const ThoranamBorder(height: 14),
          Expanded(child: body),
        ],
      ),
      floatingActionButton: events.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showGuestSheet(
                context,
                widget.appState,
                defaultEventId: _eventFilter ?? events.first.id,
              ),
              icon: const Icon(Icons.person_add_rounded),
              label: const Text('Add Guest', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
    );
  }

  Future<void> _showGuestSheet(
    BuildContext context,
    AppState appState, {
    GuestItem? existing,
    String? defaultEventId,
  }) async {
    final events = appState.upcomingEvents;
    if (events.isEmpty) return;

    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final headCtrl = TextEditingController(text: '${existing?.headcount ?? 2}');
    final arrCtrl = TextEditingController(text: existing?.arrangements ?? '');
    String eventId = existing?.eventId ?? defaultEventId ?? events.first.id;
    RsvpStatus status = existing?.status ?? RsvpStatus.pending;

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
                      existing == null ? 'Add Guest / Family' : 'Edit Guest Details',
                      style:
                          Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Guest / Family Name',
                        hintText: 'e.g., Ramesh & Kavitha Family',
                        prefixIcon: Icon(Icons.person_rounded),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Enter guest name' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: eventId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Event',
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
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: headCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'No. of Guests',
                              prefixIcon: Icon(Icons.groups_rounded),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<RsvpStatus>(
                            initialValue: status,
                            decoration: const InputDecoration(labelText: 'Invitation Status'),
                            items: RsvpStatus.values
                                .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setSheetState(() => status = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email (optional)',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: arrCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Arrangements & Requirements',
                        hintText: 'e.g., Jain meal, pickup from station, guest room...',
                        prefixIcon: Icon(Icons.room_service_rounded),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 48,
                      child: FilledButton.icon(
                        icon: Icon(existing == null ? Icons.person_add_rounded : Icons.save_rounded),
                        label: Text(existing == null ? 'Add Guest' : 'Save Changes'),
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final count = int.tryParse(headCtrl.text.trim()) ?? 1;
                          if (existing == null) {
                            await appState.addGuest(
                              eventId: eventId,
                              name: nameCtrl.text,
                              phone: phoneCtrl.text,
                              email: emailCtrl.text,
                              headcount: count,
                              status: status,
                              arrangements: arrCtrl.text,
                            );
                          } else {
                            await appState.updateGuest(
                              existing.copyWith(
                                eventId: eventId,
                                name: nameCtrl.text.trim(),
                                phone: phoneCtrl.text.trim(),
                                email: emailCtrl.text.trim(),
                                headcount: count < 1 ? 1 : count,
                                status: status,
                                arrangements: arrCtrl.text.trim(),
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
}

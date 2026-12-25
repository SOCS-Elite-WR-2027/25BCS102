import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/budget_charts.dart';
import '../widgets/festive_decor.dart';

class BudgetScreen extends StatefulWidget {
  final AppState appState;
  final String? initialEventId;
  final bool embedded;

  const BudgetScreen({
    super.key,
    required this.appState,
    this.initialEventId,
    this.embedded = false,
  });

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  String? _eventFilter;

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

    final selectedEvent = _eventFilter != null ? widget.appState.eventById(_eventFilter) : null;
    final expenses = selectedEvent != null
        ? widget.appState.expensesForEvent(selectedEvent.id)
        : widget.appState.expenses;
    final totalBudget = selectedEvent != null
        ? selectedEvent.budget
        : widget.appState.totalBudgetAllEvents();
    final totalSpent = expenses.fold(0.0, (a, b) => a + b.actualAmount);
    final totalEstimated = expenses.fold(0.0, (a, b) => a + b.estimatedAmount);
    final remaining = totalBudget - totalSpent;
    final utilization = totalBudget > 0 ? (totalSpent / totalBudget).clamp(0.0, 1.0) : 0.0;
    final isOver = remaining < 0;

    // Aggregate per ExpenseCategory for Donut + Bar charts
    final catMap = <ExpenseCategory, (double, double)>{};
    for (final c in ExpenseCategory.values) {
      final list = expenses.where((e) => e.category == c);
      final est = list.fold(0.0, (a, b) => a + b.estimatedAmount);
      final act = list.fold(0.0, (a, b) => a + b.actualAmount);
      catMap[c] = (est, act);
    }

    final slices = ExpenseCategory.values
        .map((c) => BudgetSlice(label: c.label, value: catMap[c]!.$2, color: c.color))
        .toList();

    final sortedExpenses = [...expenses]..sort((a, b) => b.date.compareTo(a.date));

    final content = SingleChildScrollView(
      child: ResponsiveBody(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 86),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.embedded && events.isNotEmpty) ...[
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: _eventFilter,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select Festival / Function',
                        prefixIcon: Icon(Icons.celebration_rounded),
                      ),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('All Events Combined')),
                        ...events.map((e) => DropdownMenuItem(value: e.id, child: Text(e.name))),
                      ],
                      onChanged: (v) => setState(() => _eventFilter = v),
                    ),
                  ),
                  if (selectedEvent != null) ...[
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: 'Edit Event Budget',
                      onPressed: () => _showEditBudgetDialog(context, widget.appState, selectedEvent),
                      icon: const Icon(Icons.edit_rounded),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
            ],

            // Budget KPI Strip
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
                        icon: Icons.savings_rounded,
                        label: 'Total Budget',
                        value: formatInr(totalBudget),
                        subtitle: selectedEvent != null ? 'Tap edit to change' : '${events.length} events',
                        accent: ThiruvilaColors.maroon,
                        onTap: selectedEvent != null
                            ? () => _showEditBudgetDialog(context, widget.appState, selectedEvent)
                            : null,
                      ),
                    ),
                    SizedBox(
                      width: w,
                      child: KpiCard(
                        icon: Icons.receipt_long_rounded,
                        label: 'Estimated',
                        value: formatInr(totalEstimated),
                        subtitle: 'Planned expenses',
                        accent: ThiruvilaColors.goldDark,
                      ),
                    ),
                    SizedBox(
                      width: w,
                      child: KpiCard(
                        icon: Icons.payments_rounded,
                        label: 'Actual Spent',
                        value: formatInr(totalSpent),
                        subtitle: '${(utilization * 100).round()}% utilized',
                        accent: ThiruvilaColors.orange,
                      ),
                    ),
                    SizedBox(
                      width: w,
                      child: KpiCard(
                        icon: isOver ? Icons.warning_amber_rounded : Icons.account_balance_wallet_rounded,
                        label: isOver ? 'Over Budget' : 'Remaining',
                        value: formatInr(remaining.abs()),
                        subtitle: isOver ? 'Reduce spending' : 'Available balance',
                        accent: isOver ? ThiruvilaColors.crimson : ThiruvilaColors.leafGreen,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),

            // Utilization bar
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Budget Utilization',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusPill(
                          label: isOver
                              ? 'OVER BUDGET'
                              : utilization >= 0.85
                                  ? 'NEAR LIMIT'
                                  : 'ON TRACK',
                          color: isOver
                              ? ThiruvilaColors.crimson
                              : utilization >= 0.85
                                  ? ThiruvilaColors.orange
                                  : ThiruvilaColors.leafGreen,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: utilization,
                        minHeight: 11,
                        backgroundColor: Theme.of(context).colorScheme.outlineVariant,
                        valueColor: AlwaysStoppedAnimation(
                          isOver
                              ? ThiruvilaColors.crimson
                              : utilization >= 0.85
                                  ? ThiruvilaColors.orange
                                  : ThiruvilaColors.gold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Charts section
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 860;
                final donutCard = Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Spending Breakdown by Category',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        const SizedBox(height: 16),
                        BudgetDonutChart(
                          slices: slices,
                          totalSpent: totalSpent,
                          totalBudget: totalBudget,
                        ),
                      ],
                    ),
                  ),
                );
                final barCard = Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Estimated vs Actual Expenses',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        const SizedBox(height: 14),
                        EstimatedVsActualChart(data: catMap),
                      ],
                    ),
                  ),
                );

                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: donutCard),
                      const SizedBox(width: 14),
                      Expanded(child: barCard),
                    ],
                  );
                }
                return Column(
                  children: [
                    donutCard,
                    const SizedBox(height: 14),
                    barCard,
                  ],
                );
              },
            ),

            const SizedBox(height: 20),
            FestiveSectionHeader(
              title: 'Expense Ledger (${sortedExpenses.length})',
              actionLabel: events.isEmpty ? null : 'Add',
              onAction: events.isEmpty
                  ? null
                  : () => _showExpenseSheet(
                        context,
                        widget.appState,
                        defaultEventId: _eventFilter ?? events.first.id,
                      ),
            ),
            const SizedBox(height: 8),

            if (sortedExpenses.isEmpty)
              EmptyStateCard(
                icon: Icons.account_balance_wallet_outlined,
                title: 'No expenses recorded yet',
                message: 'Track food, shopping, decorations, gifts, and other event arrangements.',
                actionLabel: events.isEmpty ? null : 'Add Expense',
                onAction: events.isEmpty
                    ? null
                    : () => _showExpenseSheet(
                          context,
                          widget.appState,
                          defaultEventId: _eventFilter ?? events.first.id,
                        ),
              )
            else
              Card(
                child: Column(
                  children: sortedExpenses.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final exp = entry.value;
                    final ev = widget.appState.eventById(exp.eventId);
                    final variance = exp.variance;
                    return Column(
                      children: [
                        if (idx > 0) const Divider(height: 1),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: exp.category.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(exp.category.icon, color: exp.category.color, size: 20),
                          ),
                          title: Text(
                            exp.title,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                          subtitle: Text(
                            '${exp.category.label} • ${formatShortDate(exp.date)}'
                            '${!widget.embedded && _eventFilter == null && ev != null ? ' • ${ev.name}' : ''}',
                            style: const TextStyle(fontSize: 11.8),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    formatInr(exp.actualAmount),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    variance > 0
                                        ? '+${formatInr(variance)} over'
                                        : 'Est ${formatInr(exp.estimatedAmount)}',
                                    style: TextStyle(
                                      fontSize: 10.8,
                                      fontWeight: FontWeight.w600,
                                      color: variance > 0
                                          ? ThiruvilaColors.crimson
                                          : Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              PopupMenuButton<String>(
                                onSelected: (v) async {
                                  if (v == 'edit') {
                                    _showExpenseSheet(context, widget.appState, existing: exp);
                                  } else if (v == 'delete') {
                                    final ok = await confirmDeleteDialog(
                                      context,
                                      title: 'Delete Expense?',
                                      message: 'Delete "${exp.title}" from budget records?',
                                    );
                                    if (ok) await widget.appState.deleteExpense(exp.id);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete',
                                        style: TextStyle(color: ThiruvilaColors.crimson)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          onTap: () => _showExpenseSheet(context, widget.appState, existing: exp),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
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
                onPressed: () => _showExpenseSheet(
                  context,
                  widget.appState,
                  defaultEventId: _eventFilter ?? events.first.id,
                ),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Expense', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Budget & Expenses')),
      body: Column(
        children: [
          const ThoranamBorder(height: 14),
          Expanded(child: content),
        ],
      ),
      floatingActionButton: events.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showExpenseSheet(
                context,
                widget.appState,
                defaultEventId: _eventFilter ?? events.first.id,
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Expense', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
    );
  }

  Future<void> _showEditBudgetDialog(
    BuildContext context,
    AppState appState,
    FestivalEvent event,
  ) async {
    final ctrl = TextEditingController(text: event.budget.toStringAsFixed(0));
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Budget for ${event.name}', style: const TextStyle(fontWeight: FontWeight.w800)),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Total Budget (₹)',
            prefixIcon: Icon(Icons.currency_rupee_rounded),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              final val = double.tryParse(ctrl.text.trim());
              if (val != null && val >= 0) {
                await appState.updateEventBudget(event.id, val);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _showExpenseSheet(
    BuildContext context,
    AppState appState, {
    ExpenseItem? existing,
    String? defaultEventId,
  }) async {
    final events = appState.upcomingEvents;
    if (events.isEmpty) return;

    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final estCtrl = TextEditingController(
      text: existing != null ? existing.estimatedAmount.toStringAsFixed(0) : '',
    );
    final actCtrl = TextEditingController(
      text: existing != null ? existing.actualAmount.toStringAsFixed(0) : '',
    );
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    String eventId = existing?.eventId ?? defaultEventId ?? events.first.id;
    ExpenseCategory category = existing?.category ?? ExpenseCategory.food;
    DateTime date = existing?.date ?? DateTime.now();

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
                      existing == null ? 'Add Expense' : 'Edit Expense',
                      style:
                          Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Expense Description',
                        hintText: 'e.g., Catering Advance',
                        prefixIcon: Icon(Icons.receipt_long_rounded),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Enter a description' : null,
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
                    DropdownButtonFormField<ExpenseCategory>(
                      initialValue: category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_rounded),
                      ),
                      items: ExpenseCategory.values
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
                          child: TextFormField(
                            controller: estCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Estimated (₹)',
                              prefixIcon: Icon(Icons.currency_rupee_rounded),
                            ),
                            validator: (v) {
                              final p = double.tryParse((v ?? '').trim());
                              if (p == null || p < 0) return 'Enter value';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: actCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Actual Spent (₹)',
                              prefixIcon: Icon(Icons.currency_rupee_rounded),
                            ),
                            validator: (v) {
                              final p = double.tryParse((v ?? '').trim());
                              if (p == null || p < 0) return 'Enter value';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: date,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2040),
                        );
                        if (picked != null) setSheetState(() => date = picked);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          prefixIcon: Icon(Icons.calendar_today_rounded),
                        ),
                        child: Text(formatShortDate(date)),
                      ),
                    ),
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
                        icon: Icon(existing == null ? Icons.add_rounded : Icons.save_rounded),
                        label: Text(existing == null ? 'Save Expense' : 'Update Expense'),
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final est = double.tryParse(estCtrl.text.trim()) ?? 0;
                          final act = double.tryParse(actCtrl.text.trim()) ?? 0;
                          if (existing == null) {
                            await appState.addExpense(
                              eventId: eventId,
                              title: titleCtrl.text,
                              category: category,
                              estimatedAmount: est,
                              actualAmount: act,
                              date: date,
                              notes: notesCtrl.text,
                            );
                          } else {
                            await appState.updateExpense(
                              existing.copyWith(
                                eventId: eventId,
                                title: titleCtrl.text.trim(),
                                category: category,
                                estimatedAmount: est,
                                actualAmount: act,
                                date: date,
                                notes: notesCtrl.text.trim(),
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

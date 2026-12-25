import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/festive_decor.dart';

class ShoppingScreen extends StatefulWidget {
  final AppState appState;
  final String? initialEventId;
  final bool embedded;

  const ShoppingScreen({
    super.key,
    required this.appState,
    this.initialEventId,
    this.embedded = false,
  });

  @override
  State<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends State<ShoppingScreen> {
  String? _eventFilter;
  ShoppingCategory? _catFilter;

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
        ? widget.appState.shoppingForEvent(_eventFilter!)
        : widget.appState.shoppingItems;
    final filtered = _catFilter == null
        ? scoped
        : scoped.where((s) => s.category == _catFilter).toList();

    final boughtCount = scoped.where((s) => s.isPurchased).length;
    final estTotal = scoped.fold(0.0, (a, b) => a + b.estimatedPrice);
    final boughtTotal = scoped
        .where((s) => s.isPurchased)
        .fold(0.0, (a, b) => a + b.estimatedPrice);

    final grouped = <ShoppingCategory, List<ShoppingItem>>{};
    for (final c in ShoppingCategory.values) {
      final list = filtered.where((s) => s.category == c).toList();
      if (list.isNotEmpty) grouped[c] = list;
    }

    final body = SingleChildScrollView(
      child: ResponsiveBody(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 86),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 560 ? 3 : 2;
                const spacing = 12.0;
                final w = (constraints.maxWidth - spacing * (cols - 1)) / cols;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(
                      width: w,
                      child: KpiCard(
                        icon: Icons.shopping_bag_rounded,
                        label: 'Items Bought',
                        value: '$boughtCount / ${scoped.length}',
                        subtitle: '${scoped.length - boughtCount} left to buy',
                        accent: ThiruvilaColors.teal,
                      ),
                    ),
                    SizedBox(
                      width: w,
                      child: KpiCard(
                        icon: Icons.currency_rupee_rounded,
                        label: 'Estimated Total',
                        value: formatInr(estTotal),
                        subtitle: 'Planned shopping',
                        accent: ThiruvilaColors.orange,
                      ),
                    ),
                    if (cols == 3)
                      SizedBox(
                        width: w,
                        child: KpiCard(
                          icon: Icons.check_circle_rounded,
                          label: 'Purchased Value',
                          value: formatInr(boughtTotal),
                          subtitle: 'Remaining ${formatInr(estTotal - boughtTotal)}',
                          accent: ThiruvilaColors.leafGreen,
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

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All Categories'),
                      selected: _catFilter == null,
                      onSelected: (_) => setState(() => _catFilter = null),
                    ),
                  ),
                  ...ShoppingCategory.values.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        avatar: Icon(c.icon, size: 16, color: _catFilter == c ? Colors.white : c.color),
                        label: Text(c.label),
                        selected: _catFilter == c,
                        onSelected: (_) =>
                            setState(() => _catFilter = _catFilter == c ? null : c),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            if (filtered.isEmpty)
              EmptyStateCard(
                icon: Icons.shopping_cart_outlined,
                title: 'Shopping list is empty',
                message:
                    'Add groceries, decorations, clothing, gifts, and essentials with estimated prices.',
                actionLabel: events.isEmpty ? null : 'Add Item',
                onAction: events.isEmpty
                    ? null
                    : () => _showShoppingSheet(
                          context,
                          widget.appState,
                          defaultEventId: _eventFilter ?? events.first.id,
                          defaultCategory: _catFilter,
                        ),
              )
            else
              ...grouped.entries.map((entry) {
                final cat = entry.key;
                final list = entry.value;
                final catSum = list.fold(0.0, (a, b) => a + b.estimatedPrice);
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
                                formatInr(catSum),
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
                                  color: cat.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...list.map((item) {
                          final ev = widget.appState.eventById(item.eventId);
                          return Column(
                            children: [
                              const Divider(height: 1),
                              ListTile(
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                leading: Checkbox(
                                  value: item.isPurchased,
                                  activeColor: ThiruvilaColors.leafGreen,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  onChanged: (_) =>
                                      widget.appState.toggleShoppingPurchased(item.id),
                                ),
                                title: Text(
                                  item.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                    decoration:
                                        item.isPurchased ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                                subtitle: Text(
                                  'Qty: ${item.quantity}  •  Est: ${formatInr(item.estimatedPrice)}'
                                  '${!widget.embedded && _eventFilter == null && ev != null ? '  •  ${ev.name}' : ''}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (v) async {
                                    if (v == 'edit') {
                                      _showShoppingSheet(context, widget.appState, existing: item);
                                    } else if (v == 'expense') {
                                      await widget.appState
                                          .syncShoppingItemToExpense(item, item.estimatedPrice);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Added "${item.name}" to budget expenses.',
                                            ),
                                          ),
                                        );
                                      }
                                    } else if (v == 'delete') {
                                      final ok = await confirmDeleteDialog(
                                        context,
                                        title: 'Delete Item?',
                                        message: 'Remove "${item.name}" from the shopping list?',
                                      );
                                      if (ok) {
                                        await widget.appState.deleteShoppingItem(item.id);
                                      }
                                    }
                                  },
                                  itemBuilder: (_) => const [
                                    PopupMenuItem(value: 'edit', child: Text('Edit Item')),
                                    PopupMenuItem(
                                      value: 'expense',
                                      child: Text('Log to Budget Expenses'),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete',
                                          style: TextStyle(color: ThiruvilaColors.crimson)),
                                    ),
                                  ],
                                ),
                                onTap: () =>
                                    _showShoppingSheet(context, widget.appState, existing: item),
                              ),
                            ],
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
        body: body,
        floatingActionButton: events.isEmpty
            ? null
            : FloatingActionButton.extended(
                onPressed: () => _showShoppingSheet(
                  context,
                  widget.appState,
                  defaultEventId: _eventFilter ?? events.first.id,
                  defaultCategory: _catFilter,
                ),
                icon: const Icon(Icons.add_shopping_cart_rounded),
                label: const Text('Add Item', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Shopping Lists')),
      body: Column(
        children: [
          const ThoranamBorder(height: 14),
          Expanded(child: body),
        ],
      ),
      floatingActionButton: events.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showShoppingSheet(
                context,
                widget.appState,
                defaultEventId: _eventFilter ?? events.first.id,
                defaultCategory: _catFilter,
              ),
              icon: const Icon(Icons.add_shopping_cart_rounded),
              label: const Text('Add Item', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
    );
  }

  Future<void> _showShoppingSheet(
    BuildContext context,
    AppState appState, {
    ShoppingItem? existing,
    String? defaultEventId,
    ShoppingCategory? defaultCategory,
  }) async {
    final events = appState.upcomingEvents;
    if (events.isEmpty) return;

    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final qtyCtrl = TextEditingController(text: existing?.quantity ?? '1');
    final priceCtrl = TextEditingController(
      text: existing != null ? existing.estimatedPrice.toStringAsFixed(0) : '',
    );
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    String eventId = existing?.eventId ?? defaultEventId ?? events.first.id;
    ShoppingCategory category = existing?.category ?? defaultCategory ?? ShoppingCategory.groceries;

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
                      existing == null ? 'Add Shopping Item' : 'Edit Shopping Item',
                      style:
                          Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Item Name',
                        hintText: 'e.g., Fresh Marigold Strings',
                        prefixIcon: Icon(Icons.shopping_bag_rounded),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Enter an item name' : null,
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
                    DropdownButtonFormField<ShoppingCategory>(
                      initialValue: category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category_rounded),
                      ),
                      items: ShoppingCategory.values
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
                            controller: qtyCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Quantity',
                              hintText: 'e.g., 2 kg',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Est. Price (₹)',
                              prefixIcon: Icon(Icons.currency_rupee_rounded),
                            ),
                            validator: (v) {
                              final p = double.tryParse((v ?? '').trim());
                              if (p == null || p < 0) return 'Enter price';
                              return null;
                            },
                          ),
                        ),
                      ],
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
                        label: Text(existing == null ? 'Add to List' : 'Save Changes'),
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
                          if (existing == null) {
                            await appState.addShoppingItem(
                              eventId: eventId,
                              name: nameCtrl.text,
                              quantity: qtyCtrl.text,
                              estimatedPrice: price,
                              category: category,
                              notes: notesCtrl.text,
                            );
                          } else {
                            await appState.updateShoppingItem(
                              existing.copyWith(
                                eventId: eventId,
                                name: nameCtrl.text.trim(),
                                quantity: qtyCtrl.text.trim(),
                                estimatedPrice: price,
                                category: category,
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

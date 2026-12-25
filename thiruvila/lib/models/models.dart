import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Format Indian Rupee currency nicely (e.g., ₹25,000).
final NumberFormat _inrFormat = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

String formatInr(double value) => _inrFormat.format(value);

String formatShortDate(DateTime date) => DateFormat('dd MMM yyyy').format(date);

String formatDayMonth(DateTime date) => DateFormat('dd MMM').format(date);

// -----------------------------------------------------------------------------
// ENUMS
// -----------------------------------------------------------------------------

enum EventType {
  pongal('Pongal', Icons.wb_sunny_rounded, Color(0xFFE66A1F), 'Harvest & sun festival'),
  diwali('Diwali', Icons.local_fire_department_rounded, Color(0xFFD4A017), 'Festival of lights'),
  tamilNewYear('Tamil New Year', Icons.auto_awesome_rounded, Color(0xFF9C720A), 'Puthandu celebration'),
  wedding('Wedding', Icons.favorite_rounded, Color(0xFF8E2438), 'Grand marriage ceremony'),
  birthday('Birthday Celebration', Icons.cake_rounded, Color(0xFF7B3F61), 'Joyful birthday gathering'),
  housewarming('Housewarming', Icons.home_rounded, Color(0xFF2E7D32), 'Grihapravesam ceremony'),
  babyShower('Baby Shower', Icons.child_friendly_rounded, Color(0xFF0E6B6B), 'Valaikappu blessing'),
  familyFunction('Family Function', Icons.groups_rounded, Color(0xFF6D1A2B), 'Family reunion & feast');

  const EventType(this.label, this.icon, this.accentColor, this.subtitle);
  final String label;
  final IconData icon;
  final Color accentColor;
  final String subtitle;

  static EventType fromName(String? name) => EventType.values.firstWhere(
        (e) => e.name == name,
        orElse: () => EventType.familyFunction,
      );
}

enum TaskCategory {
  houseCleaning('House Cleaning', Icons.cleaning_services_rounded, Color(0xFF0E6B6B)),
  shopping('Shopping', Icons.shopping_bag_rounded, Color(0xFFE66A1F)),
  decorations('Decorations', Icons.celebration_rounded, Color(0xFFD4A017)),
  sweetsAndFood('Sweets & Food', Icons.restaurant_rounded, Color(0xFF8E2438)),
  guestArrangements('Guest Arrangements', Icons.people_alt_rounded, Color(0xFF3E5F8A)),
  traditionalRituals('Traditional Rituals', Icons.self_improvement_rounded, Color(0xFF6D1A2B)),
  eventDayPreps('Event-Day Preps', Icons.event_available_rounded, Color(0xFF2E7D32));

  const TaskCategory(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  static TaskCategory fromName(String? name) => TaskCategory.values.firstWhere(
        (e) => e.name == name,
        orElse: () => TaskCategory.eventDayPreps,
      );
}

enum TaskPriority {
  high('High', Color(0xFFB71C1C)),
  medium('Medium', Color(0xFFE66A1F)),
  low('Low', Color(0xFF2E7D32));

  const TaskPriority(this.label, this.color);
  final String label;
  final Color color;

  static TaskPriority fromName(String? name) => TaskPriority.values.firstWhere(
        (e) => e.name == name,
        orElse: () => TaskPriority.medium,
      );
}

enum ShoppingCategory {
  groceries('Groceries', Icons.local_grocery_store_rounded, Color(0xFF2E7D32)),
  decorations('Decorations', Icons.yard_rounded, Color(0xFFD4A017)),
  clothing('Clothing', Icons.checkroom_rounded, Color(0xFF8E2438)),
  gifts('Gifts', Icons.card_giftcard_rounded, Color(0xFFE66A1F)),
  essentials('Other Essentials', Icons.inventory_2_rounded, Color(0xFF0E6B6B));

  const ShoppingCategory(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  static ShoppingCategory fromName(String? name) => ShoppingCategory.values.firstWhere(
        (e) => e.name == name,
        orElse: () => ShoppingCategory.essentials,
      );
}

enum ExpenseCategory {
  food('Food', Icons.restaurant_menu_rounded, Color(0xFF6D1A2B)),
  shopping('Shopping', Icons.shopping_cart_rounded, Color(0xFFE66A1F)),
  decorations('Decorations', Icons.auto_awesome_rounded, Color(0xFFD4A017)),
  gifts('Gifts', Icons.card_giftcard_rounded, Color(0xFF0E6B6B)),
  other('Other Arrangements', Icons.receipt_long_rounded, Color(0xFF2E7D32));

  const ExpenseCategory(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  static ExpenseCategory fromName(String? name) => ExpenseCategory.values.firstWhere(
        (e) => e.name == name,
        orElse: () => ExpenseCategory.other,
      );
}

enum RsvpStatus {
  pending('Pending', Color(0xFFB8860B), Icons.hourglass_empty_rounded),
  invited('Invited', Color(0xFF0E6B6B), Icons.mark_email_read_rounded),
  confirmed('Confirmed', Color(0xFF2E7D32), Icons.check_circle_rounded),
  declined('Declined', Color(0xFFB71C1C), Icons.cancel_rounded);

  const RsvpStatus(this.label, this.color, this.icon);
  final String label;
  final Color color;
  final IconData icon;

  static RsvpStatus fromName(String? name) => RsvpStatus.values.firstWhere(
        (e) => e.name == name,
        orElse: () => RsvpStatus.pending,
      );
}

enum NotificationKind {
  event('Event', Icons.event_rounded, Color(0xFF6D1A2B)),
  task('Task', Icons.task_alt_rounded, Color(0xFFE66A1F)),
  shopping('Shopping', Icons.shopping_bag_rounded, Color(0xFF0E6B6B)),
  budget('Budget', Icons.account_balance_wallet_rounded, Color(0xFFB71C1C)),
  guest('Guest', Icons.people_rounded, Color(0xFF3E5F8A)),
  activity('Activity', Icons.notifications_active_rounded, Color(0xFF2E7D32));

  const NotificationKind(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  static NotificationKind fromName(String? name) => NotificationKind.values.firstWhere(
        (e) => e.name == name,
        orElse: () => NotificationKind.event,
      );
}

// -----------------------------------------------------------------------------
// MODELS
// -----------------------------------------------------------------------------

class UserAccount {
  final String id;
  final String name;
  final String familyName;
  final String email;
  final String salt;
  final String passwordHash;
  final DateTime createdAt;

  const UserAccount({
    required this.id,
    required this.name,
    required this.familyName,
    required this.email,
    required this.salt,
    required this.passwordHash,
    required this.createdAt,
  });

  UserAccount copyWith({String? name, String? familyName}) => UserAccount(
        id: id,
        name: name ?? this.name,
        familyName: familyName ?? this.familyName,
        email: email,
        salt: salt,
        passwordHash: passwordHash,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'familyName': familyName,
        'email': email,
        'salt': salt,
        'passwordHash': passwordHash,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
        id: json['id'] as String,
        name: json['name'] as String,
        familyName: json['familyName'] as String? ?? 'Family',
        email: json['email'] as String,
        salt: json['salt'] as String,
        passwordHash: json['passwordHash'] as String,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class FamilyMember {
  final String id;
  final String name;
  final String relation;
  final String phone;
  final int colorIndex;

  const FamilyMember({
    required this.id,
    required this.name,
    required this.relation,
    this.phone = '',
    this.colorIndex = 0,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'F';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  FamilyMember copyWith({
    String? name,
    String? relation,
    String? phone,
    int? colorIndex,
  }) =>
      FamilyMember(
        id: id,
        name: name ?? this.name,
        relation: relation ?? this.relation,
        phone: phone ?? this.phone,
        colorIndex: colorIndex ?? this.colorIndex,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'relation': relation,
        'phone': phone,
        'colorIndex': colorIndex,
      };

  factory FamilyMember.fromJson(Map<String, dynamic> json) => FamilyMember(
        id: json['id'] as String,
        name: json['name'] as String,
        relation: json['relation'] as String? ?? 'Family',
        phone: json['phone'] as String? ?? '',
        colorIndex: json['colorIndex'] as int? ?? 0,
      );
}

class FestivalEvent {
  final String id;
  final String name;
  final EventType type;
  final DateTime date;
  final String time;
  final String location;
  final String description;
  final double budget;

  const FestivalEvent({
    required this.id,
    required this.name,
    required this.type,
    required this.date,
    this.time = '09:00 AM',
    this.location = 'Home',
    this.description = '',
    this.budget = 25000,
  });

  int get daysRemaining {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDay = DateTime(date.year, date.month, date.day);
    return eventDay.difference(today).inDays;
  }

  String get countdownLabel {
    final d = daysRemaining;
    if (d == 0) return 'Today!';
    if (d == 1) return 'Tomorrow';
    if (d < 0) return '${d.abs()}d ago';
    return '$d days left';
  }

  FestivalEvent copyWith({
    String? name,
    EventType? type,
    DateTime? date,
    String? time,
    String? location,
    String? description,
    double? budget,
  }) =>
      FestivalEvent(
        id: id,
        name: name ?? this.name,
        type: type ?? this.type,
        date: date ?? this.date,
        time: time ?? this.time,
        location: location ?? this.location,
        description: description ?? this.description,
        budget: budget ?? this.budget,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'date': date.toIso8601String(),
        'time': time,
        'location': location,
        'description': description,
        'budget': budget,
      };

  factory FestivalEvent.fromJson(Map<String, dynamic> json) => FestivalEvent(
        id: json['id'] as String,
        name: json['name'] as String,
        type: EventType.fromName(json['type'] as String?),
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        time: json['time'] as String? ?? '09:00 AM',
        location: json['location'] as String? ?? 'Home',
        description: json['description'] as String? ?? '',
        budget: (json['budget'] as num?)?.toDouble() ?? 0,
      );
}

class TaskItem {
  final String id;
  final String eventId;
  final String title;
  final String notes;
  final TaskCategory category;
  final TaskPriority priority;
  final String? assignedMemberId;
  final bool isCompleted;
  final DateTime? dueDate;
  final DateTime? completedAt;

  const TaskItem({
    required this.id,
    required this.eventId,
    required this.title,
    this.notes = '',
    required this.category,
    this.priority = TaskPriority.medium,
    this.assignedMemberId,
    this.isCompleted = false,
    this.dueDate,
    this.completedAt,
  });

  TaskItem copyWith({
    String? eventId,
    String? title,
    String? notes,
    TaskCategory? category,
    TaskPriority? priority,
    String? assignedMemberId,
    bool clearAssignee = false,
    bool? isCompleted,
    DateTime? dueDate,
    bool clearDueDate = false,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) =>
      TaskItem(
        id: id,
        eventId: eventId ?? this.eventId,
        title: title ?? this.title,
        notes: notes ?? this.notes,
        category: category ?? this.category,
        priority: priority ?? this.priority,
        assignedMemberId: clearAssignee ? null : (assignedMemberId ?? this.assignedMemberId),
        isCompleted: isCompleted ?? this.isCompleted,
        dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
        completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'eventId': eventId,
        'title': title,
        'notes': notes,
        'category': category.name,
        'priority': priority.name,
        'assignedMemberId': assignedMemberId,
        'isCompleted': isCompleted,
        'dueDate': dueDate?.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
        id: json['id'] as String,
        eventId: json['eventId'] as String,
        title: json['title'] as String,
        notes: json['notes'] as String? ?? '',
        category: TaskCategory.fromName(json['category'] as String?),
        priority: TaskPriority.fromName(json['priority'] as String?),
        assignedMemberId: json['assignedMemberId'] as String?,
        isCompleted: json['isCompleted'] as bool? ?? false,
        dueDate: json['dueDate'] != null ? DateTime.tryParse(json['dueDate'] as String) : null,
        completedAt:
            json['completedAt'] != null ? DateTime.tryParse(json['completedAt'] as String) : null,
      );
}

class ShoppingItem {
  final String id;
  final String eventId;
  final String name;
  final String quantity;
  final double estimatedPrice;
  final ShoppingCategory category;
  final bool isPurchased;
  final String notes;

  const ShoppingItem({
    required this.id,
    required this.eventId,
    required this.name,
    this.quantity = '1',
    this.estimatedPrice = 0,
    required this.category,
    this.isPurchased = false,
    this.notes = '',
  });

  ShoppingItem copyWith({
    String? eventId,
    String? name,
    String? quantity,
    double? estimatedPrice,
    ShoppingCategory? category,
    bool? isPurchased,
    String? notes,
  }) =>
      ShoppingItem(
        id: id,
        eventId: eventId ?? this.eventId,
        name: name ?? this.name,
        quantity: quantity ?? this.quantity,
        estimatedPrice: estimatedPrice ?? this.estimatedPrice,
        category: category ?? this.category,
        isPurchased: isPurchased ?? this.isPurchased,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'eventId': eventId,
        'name': name,
        'quantity': quantity,
        'estimatedPrice': estimatedPrice,
        'category': category.name,
        'isPurchased': isPurchased,
        'notes': notes,
      };

  factory ShoppingItem.fromJson(Map<String, dynamic> json) => ShoppingItem(
        id: json['id'] as String,
        eventId: json['eventId'] as String,
        name: json['name'] as String,
        quantity: json['quantity'] as String? ?? '1',
        estimatedPrice: (json['estimatedPrice'] as num?)?.toDouble() ?? 0,
        category: ShoppingCategory.fromName(json['category'] as String?),
        isPurchased: json['isPurchased'] as bool? ?? false,
        notes: json['notes'] as String? ?? '',
      );
}

class ExpenseItem {
  final String id;
  final String eventId;
  final String title;
  final ExpenseCategory category;
  final double estimatedAmount;
  final double actualAmount;
  final DateTime date;
  final String notes;

  const ExpenseItem({
    required this.id,
    required this.eventId,
    required this.title,
    required this.category,
    required this.estimatedAmount,
    required this.actualAmount,
    required this.date,
    this.notes = '',
  });

  double get variance => actualAmount - estimatedAmount;

  ExpenseItem copyWith({
    String? eventId,
    String? title,
    ExpenseCategory? category,
    double? estimatedAmount,
    double? actualAmount,
    DateTime? date,
    String? notes,
  }) =>
      ExpenseItem(
        id: id,
        eventId: eventId ?? this.eventId,
        title: title ?? this.title,
        category: category ?? this.category,
        estimatedAmount: estimatedAmount ?? this.estimatedAmount,
        actualAmount: actualAmount ?? this.actualAmount,
        date: date ?? this.date,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'eventId': eventId,
        'title': title,
        'category': category.name,
        'estimatedAmount': estimatedAmount,
        'actualAmount': actualAmount,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  factory ExpenseItem.fromJson(Map<String, dynamic> json) => ExpenseItem(
        id: json['id'] as String,
        eventId: json['eventId'] as String,
        title: json['title'] as String,
        category: ExpenseCategory.fromName(json['category'] as String?),
        estimatedAmount: (json['estimatedAmount'] as num?)?.toDouble() ?? 0,
        actualAmount: (json['actualAmount'] as num?)?.toDouble() ?? 0,
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        notes: json['notes'] as String? ?? '',
      );
}

class GuestItem {
  final String id;
  final String eventId;
  final String name;
  final String phone;
  final String email;
  final int headcount;
  final RsvpStatus status;
  final String arrangements;

  const GuestItem({
    required this.id,
    required this.eventId,
    required this.name,
    this.phone = '',
    this.email = '',
    this.headcount = 1,
    this.status = RsvpStatus.pending,
    this.arrangements = '',
  });

  GuestItem copyWith({
    String? eventId,
    String? name,
    String? phone,
    String? email,
    int? headcount,
    RsvpStatus? status,
    String? arrangements,
  }) =>
      GuestItem(
        id: id,
        eventId: eventId ?? this.eventId,
        name: name ?? this.name,
        phone: phone ?? this.phone,
        email: email ?? this.email,
        headcount: headcount ?? this.headcount,
        status: status ?? this.status,
        arrangements: arrangements ?? this.arrangements,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'eventId': eventId,
        'name': name,
        'phone': phone,
        'email': email,
        'headcount': headcount,
        'status': status.name,
        'arrangements': arrangements,
      };

  factory GuestItem.fromJson(Map<String, dynamic> json) => GuestItem(
        id: json['id'] as String,
        eventId: json['eventId'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String? ?? '',
        email: json['email'] as String? ?? '',
        headcount: json['headcount'] as int? ?? 1,
        status: RsvpStatus.fromName(json['status'] as String?),
        arrangements: json['arrangements'] as String? ?? '',
      );
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final NotificationKind kind;
  final DateTime createdAt;
  final bool isRead;
  final String? eventId;
  final bool isAutoGenerated;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.kind,
    required this.createdAt,
    this.isRead = false,
    this.eventId,
    this.isAutoGenerated = false,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        kind: kind,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
        eventId: eventId,
        isAutoGenerated: isAutoGenerated,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'kind': kind.name,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
        'eventId': eventId,
        'isAutoGenerated': isAutoGenerated,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        kind: NotificationKind.fromName(json['kind'] as String?),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        isRead: json['isRead'] as bool? ?? false,
        eventId: json['eventId'] as String?,
        isAutoGenerated: json['isAutoGenerated'] as bool? ?? false,
      );
}

class CustomReminder {
  final String id;
  final String title;
  final String notes;
  final DateTime remindAt;
  final String? eventId;
  final bool isDone;

  const CustomReminder({
    required this.id,
    required this.title,
    this.notes = '',
    required this.remindAt,
    this.eventId,
    this.isDone = false,
  });

  CustomReminder copyWith({
    String? title,
    String? notes,
    DateTime? remindAt,
    String? eventId,
    bool? isDone,
  }) =>
      CustomReminder(
        id: id,
        title: title ?? this.title,
        notes: notes ?? this.notes,
        remindAt: remindAt ?? this.remindAt,
        eventId: eventId ?? this.eventId,
        isDone: isDone ?? this.isDone,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'remindAt': remindAt.toIso8601String(),
        'eventId': eventId,
        'isDone': isDone,
      };

  factory CustomReminder.fromJson(Map<String, dynamic> json) => CustomReminder(
        id: json['id'] as String,
        title: json['title'] as String,
        notes: json['notes'] as String? ?? '',
        remindAt: DateTime.tryParse(json['remindAt'] as String? ?? '') ?? DateTime.now(),
        eventId: json['eventId'] as String?,
        isDone: json['isDone'] as bool? ?? false,
      );
}

class HouseholdData {
  final List<FestivalEvent> events;
  final List<FamilyMember> familyMembers;
  final List<TaskItem> tasks;
  final List<ShoppingItem> shoppingItems;
  final List<ExpenseItem> expenses;
  final List<GuestItem> guests;
  final List<AppNotification> notifications;
  final List<CustomReminder> reminders;

  const HouseholdData({
    this.events = const [],
    this.familyMembers = const [],
    this.tasks = const [],
    this.shoppingItems = const [],
    this.expenses = const [],
    this.guests = const [],
    this.notifications = const [],
    this.reminders = const [],
  });

  Map<String, dynamic> toJson() => {
        'events': events.map((e) => e.toJson()).toList(),
        'familyMembers': familyMembers.map((e) => e.toJson()).toList(),
        'tasks': tasks.map((e) => e.toJson()).toList(),
        'shoppingItems': shoppingItems.map((e) => e.toJson()).toList(),
        'expenses': expenses.map((e) => e.toJson()).toList(),
        'guests': guests.map((e) => e.toJson()).toList(),
        'notifications': notifications.map((e) => e.toJson()).toList(),
        'reminders': reminders.map((e) => e.toJson()).toList(),
      };

  factory HouseholdData.fromJson(Map<String, dynamic> json) => HouseholdData(
        events: ((json['events'] as List?) ?? [])
            .map((e) => FestivalEvent.fromJson(e as Map<String, dynamic>))
            .toList(),
        familyMembers: ((json['familyMembers'] as List?) ?? [])
            .map((e) => FamilyMember.fromJson(e as Map<String, dynamic>))
            .toList(),
        tasks: ((json['tasks'] as List?) ?? [])
            .map((e) => TaskItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        shoppingItems: ((json['shoppingItems'] as List?) ?? [])
            .map((e) => ShoppingItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        expenses: ((json['expenses'] as List?) ?? [])
            .map((e) => ExpenseItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        guests: ((json['guests'] as List?) ?? [])
            .map((e) => GuestItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        notifications: ((json['notifications'] as List?) ?? [])
            .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
            .toList(),
        reminders: ((json['reminders'] as List?) ?? [])
            .map((e) => CustomReminder.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

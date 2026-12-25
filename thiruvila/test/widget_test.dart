import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thiruvila/data/local_database.dart';
import 'package:thiruvila/main.dart';
import 'package:thiruvila/models/models.dart';
import 'package:thiruvila/state/app_state.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('auth, persistence, starter checklists, budget & guest calculations work', () async {
    final db = LocalDatabase();
    await db.init();
    final state = AppState(db);

    // Register a clean household account
    final regErr = await state.register(
      name: 'Kavitha',
      familyName: 'Kavitha Family',
      email: 'kavitha@example.com',
      password: 'password123',
      loadSampleData: false,
    );
    expect(regErr, isNull);
    expect(state.isLoggedIn, isTrue);

    // Create event with 7 starter tasks
    final ev = await state.addEvent(
      name: 'Diwali Night 2027',
      type: EventType.diwali,
      date: DateTime.now().add(const Duration(days: 10)),
      time: '06:00 PM',
      location: 'Coimbatore Home',
      description: 'Lights & sweets',
      budget: 20000,
    );
    expect(state.tasksForEvent(ev.id).length, 7);

    // Add family member & assign task, then complete it to generate activity alert
    await state.addFamilyMember(name: 'Arun', relation: 'Anna');
    final arun = state.familyMembers.first;
    final firstTask = state.tasksForEvent(ev.id).first;
    await state.updateTask(firstTask.copyWith(assignedMemberId: arun.id));
    final msg = await state.toggleTaskCompletion(firstTask.id);
    expect(msg, contains('Arun'));
    expect(state.notifications.any((n) => n.title.contains('Arun')), isTrue);

    // Add shopping item & sync to budget expense
    await state.addShoppingItem(
      eventId: ev.id,
      name: 'Clay Diyas',
      quantity: '24 pcs',
      estimatedPrice: 600,
      category: ShoppingCategory.decorations,
    );
    await state.syncShoppingItemToExpense(state.shoppingItems.first, 550);
    expect(state.totalSpentForEvent(ev.id), 550);
    expect(ev.budget - state.totalSpentForEvent(ev.id), 19450);

    // Guests RSVP headcount
    await state.addGuest(
      eventId: ev.id,
      name: 'Meera Family',
      headcount: 4,
      status: RsvpStatus.confirmed,
    );
    await state.addGuest(
      eventId: ev.id,
      name: 'Ravi',
      headcount: 2,
      status: RsvpStatus.invited,
    );
    expect(state.confirmedGuestsForEvent(ev.id), 4);

    // Verify smart reminders generated for approaching event
    expect(state.smartAlerts, isNotEmpty);

    // Logout, wrong password fails, re-login restores saved data
    await state.logout();
    expect(state.isLoggedIn, isFalse);
    expect(await state.login(email: 'kavitha@example.com', password: 'wrong'), isNotNull);
    expect(await state.login(email: 'kavitha@example.com', password: 'password123'), isNull);
    expect(state.events.length, 1);
    expect(state.events.first.name, 'Diwali Night 2027');
    expect(state.familyMembers.length, 1);
    expect(state.totalSpentForEvent(ev.id), 550);
    expect(state.confirmedGuestsForEvent(ev.id), 4);
  });

  testWidgets('THIRUVILA auth screen logs into demo household dashboard', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final db = LocalDatabase();
    await db.init();
    final state = AppState(db)..loadSession();

    await tester.pumpWidget(ThiruvilaApp(appState: state));
    await tester.pumpAndSettle();

    expect(find.text('THIRUVILA'), findsWidgets);
    expect(find.text('Explore Demo Family Account'), findsOneWidget);

    await tester.tap(find.text('Explore Demo Family Account'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sundaram Family'), findsOneWidget);
    expect(find.text('Thai Pongal 2027'), findsWidgets);
    expect(find.text('Quick Actions'), findsOneWidget);
  });

  testWidgets('mobile viewport renders Home, Tasks, Budget, and Guests without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final db = LocalDatabase();
    await db.init();
    final state = AppState(db);
    await state.loginDemo();

    await tester.pumpWidget(ThiruvilaApp(appState: state));
    await tester.pumpAndSettle();

    expect(find.text('THIRUVILA'), findsOneWidget);
    expect(find.text('Thai Pongal 2027'), findsWidgets);

    // Navigate to Tasks tab
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Task Checklists'), findsOneWidget);

    // Navigate to Budget tab
    await tester.tap(find.text('Budget'));
    await tester.pumpAndSettle();
    expect(find.text('Budget & Expenses'), findsOneWidget);
    expect(find.text('Spending Breakdown by Category'), findsOneWidget);

    // Navigate to More -> Guests
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guest Management'));
    await tester.pumpAndSettle();
    expect(find.text('Guest Management'), findsOneWidget);
  });
}

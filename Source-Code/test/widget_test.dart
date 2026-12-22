import 'package:calendarcraft/app.dart';
import 'package:calendarcraft/data/local_storage_repository.dart';
import 'package:calendarcraft/data/seed_data.dart';
import 'package:calendarcraft/state/calendar_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepo extends LocalStorageRepository {
  _FakeRepo(this.snapshot);
  final CalendarStoreSnapshot snapshot;
  @override
  Future<CalendarStoreSnapshot> load() async => snapshot;
  @override
  Future<void> save(CalendarStoreSnapshot snapshot) async {}
}

void main() {
  testWidgets('renders the four-tab CalendarCraft shell', (tester) async {
    final controller = CalendarController(_FakeRepo(SeedData.build(now: DateTime(2026, 12, 22, 9))));
    await controller.load();

    await tester.pumpWidget(CalendarCraftApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('CalendarCraft'), findsOneWidget);
    for (final label in <String>['Unified', 'Slots', 'Focus', 'Booking']) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text('Slots'));
    await tester.pumpAndSettle();
    expect(find.text('Smart free slots'), findsOneWidget);
  });
}

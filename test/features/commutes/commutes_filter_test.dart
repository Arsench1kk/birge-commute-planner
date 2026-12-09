import 'package:birge_commute_planner/features/commutes/commutes_notifier.dart';
import 'package:birge_commute_planner/features/commutes/commutes_screen.dart';
import 'package:birge_commute_planner/features/commutes/fake_commutes_repository.dart';
import 'package:birge_commute_planner/features/locations/fake_locations_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('a chip with no matches offers to show every plan', (
    tester,
  ) async {
    // The only saved plan is a study trip.
    final state = CommutesNotifier(
      FakeCommutesRepository(),
      FakeLocationsRepository(),
      () async {},
    );
    addTearDown(state.dispose);
    await state.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: CommutesScreen())),
      ),
    );
    expect(find.text('Abay → Satpayev'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Работа'));
    await tester.pumpAndSettle();
    expect(find.text('Abay → Satpayev'), findsNothing);
    expect(find.text('Нет поездок этого типа.'), findsOneWidget);

    await tester.tap(find.text('Показать все'));
    await tester.pumpAndSettle();
    expect(find.text('Abay → Satpayev'), findsOneWidget);
  });

  testWidgets('an empty collection still offers to plan a trip', (
    tester,
  ) async {
    final state = CommutesNotifier(
      FakeCommutesRepository(seed: const []),
      FakeLocationsRepository(),
      () async {},
    );
    addTearDown(state.dispose);
    await state.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: CommutesScreen())),
      ),
    );
    expect(
      find.text('У вас пока нет поездок. Добавьте первую.'),
      findsOneWidget,
    );
    expect(find.text('Запланировать'), findsOneWidget);
    expect(find.text('Показать все'), findsNothing);
  });
}

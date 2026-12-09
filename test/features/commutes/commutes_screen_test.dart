import 'package:birge_commute_planner/core/api/api_exception.dart';
import 'package:birge_commute_planner/features/commutes/commutes_notifier.dart';
import 'package:birge_commute_planner/features/commutes/commutes_screen.dart';
import 'package:birge_commute_planner/features/commutes/fake_commutes_repository.dart';
import 'package:birge_commute_planner/features/locations/fake_locations_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('collection shows honest offline state and Retry', (
    tester,
  ) async {
    final repo = FakeCommutesRepository()
      ..nextError = const NoConnectionException();
    final state = CommutesNotifier(
      repo,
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
    expect(find.textContaining('Нет соединения'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Abay → Satpayev'), findsOneWidget);
  });

  testWidgets('server error shows its status and Retry restores the list', (
    tester,
  ) async {
    final repo = FakeCommutesRepository()
      ..nextError = const ServerException(503);
    final state = CommutesNotifier(
      repo,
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
    expect(find.text('Сервер недоступен (HTTP 503).'), findsOneWidget);
    expect(find.text('Abay → Satpayev'), findsNothing);
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Сервер недоступен (HTTP 503).'), findsNothing);
    expect(find.text('Abay → Satpayev'), findsOneWidget);
  });
}

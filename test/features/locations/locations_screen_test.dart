import 'package:birge_commute_planner/core/api/api_exception.dart';
import 'package:birge_commute_planner/features/locations/fake_locations_repository.dart';
import 'package:birge_commute_planner/features/locations/locations_notifier.dart';
import 'package:birge_commute_planner/features/locations/locations_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets(
    'catalogue 503 shows its status and retry displays places on a wide layout',
    (tester) async {
      final repo = FakeLocationsRepository()
        ..nextError = const ServerException(503);
      final state = LocationsNotifier(repo, 'Abay');
      addTearDown(state.dispose);
      await state.load();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: state,
          child: const MaterialApp(home: Scaffold(body: LocationsScreen())),
        ),
      );
      expect(find.textContaining('503'), findsOneWidget);
      await tester.tap(find.text('Повторить'));
      await tester.pumpAndSettle();
      expect(find.text('Абай'), findsOneWidget);
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 2);
    },
  );
  testWidgets('narrow catalogue remains usable with a 2x text scaler', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 740);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final state = LocationsNotifier(FakeLocationsRepository(), 'Abay');
    addTearDown(state.dispose);
    await state.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child ?? const SizedBox.shrink(),
          ),
          home: const Scaffold(body: LocationsScreen()),
        ),
      ),
    );
    expect(find.text('Абай'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo search shows other streets and explains missing coverage', (
    tester,
  ) async {
    final state = LocationsNotifier(FakeLocationsRepository(), '', demo: true);
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: LocationsScreen())),
      ),
    );
    expect(find.text('Офлайн-демо · ограниченный каталог'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Алматы Тимирязева');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('улица Тимирязева'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'несуществующая улица');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Этого места нет в демо-каталоге.'), findsOneWidget);
  });
}

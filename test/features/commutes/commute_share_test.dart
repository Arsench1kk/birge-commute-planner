import 'package:birge_commute_planner/features/commutes/commute_details.dart';
import 'package:birge_commute_planner/features/commutes/commute_details_screen.dart';
import 'package:birge_commute_planner/features/commutes/commutes_notifier.dart';
import 'package:birge_commute_planner/features/commutes/fake_commutes_repository.dart';
import 'package:birge_commute_planner/features/locations/fake_locations_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  const fullText =
      'Учёба: Абай → Сатпаева · к 08:30 · Пн, Вт, Ср, Чт, Пт · с 2026-01-01';

  test('share text names both catalogue places and the schedule', () {
    final details = CommuteDetails.join(
      FakeCommutesRepository.sample,
      FakeLocationsRepository.places,
    );
    expect(details.shareText(), fullText);
  });

  test('share text falls back to the search for a missing place', () {
    final details = CommuteDetails.join(FakeCommutesRepository.sample, [
      FakeLocationsRepository.ab,
    ]);
    expect(details.shareText(), startsWith('Учёба: Абай → Satpayev · '));
  });

  testWidgets('the details action copies the plan to the clipboard', (
    tester,
  ) async {
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    final state = CommutesNotifier(
      FakeCommutesRepository(),
      FakeLocationsRepository(),
      () async {},
    );
    addTearDown(state.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: CommuteDetailsScreen(id: 'demo')),
      ),
    );
    await tester.pumpAndSettle();

    // The details list is lazy: scroll until the action is built.
    final share = find.text('Поделиться текстом');
    await tester.scrollUntilVisible(share, 200);
    await tester.tap(share);
    await tester.pumpAndSettle();
    expect(copied, fullText);
    expect(find.text('Поездка скопирована'), findsOneWidget);
  });
}

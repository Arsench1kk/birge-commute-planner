import 'package:birge_commute_planner/core/api/api_exception.dart';
import 'package:birge_commute_planner/core/ui/birge_app.dart';
import 'package:birge_commute_planner/features/account/account_notifier.dart';
import 'package:birge_commute_planner/features/commutes/commute_form_screen.dart';
import 'package:birge_commute_planner/features/commutes/fake_commutes_repository.dart';
import 'package:birge_commute_planner/features/locations/fake_locations_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../features/account/test_account_repository.dart';

void main() {
  Widget app(AccountNotifier account, FakeCommutesRepository commutes) =>
      ChangeNotifierProvider.value(
        value: account,
        child: BirgeApp(
          locations: FakeLocationsRepository(),
          commutes: commutes,
          package: PackageInfo(
            appName: 'BIRGE',
            packageName: 'test',
            version: '1.0.0',
            buildNumber: '1',
          ),
        ),
      );

  testWidgets(
    'auth gate validates input and signed-in entry is the catalogue',
    (tester) async {
      final account = AccountNotifier(TestAccountRepository(), signedIn: false);
      addTearDown(account.dispose);
      await tester.pumpWidget(app(account, FakeCommutesRepository()));
      await tester.tap(find.text('Войти'));
      await tester.pumpAndSettle();
      expect(find.text('Введите адрес электронной почты'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'commute@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'birge2026');
      await tester.tap(find.text('Войти'));
      await tester.pumpAndSettle();
      expect(find.text('Места Алматы'), findsOneWidget);
      expect(find.text('Абай'), findsOneWidget);
    },
  );

  testWidgets(
    'refreshing a restored session with 401 takes the user to login',
    (tester) async {
      final repository = TestAccountRepository()..signedIn = true;
      final account = AccountNotifier(repository, signedIn: true);
      addTearDown(account.dispose);
      final fake = FakeCommutesRepository()
        ..nextError = const UnauthorizedException();
      await tester.pumpWidget(app(account, fake));
      await tester.pumpAndSettle();
      expect(find.text('Войти'), findsOneWidget);
      expect(find.textContaining('Сессия закончилась'), findsOneWidget);
      expect(repository.signedIn, isFalse);
    },
  );

  testWidgets('fake flow opens details, edits, and confirms deletion', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(800, 1000);
    addTearDown(tester.view.resetPhysicalSize);
    final account = AccountNotifier(TestAccountRepository(), signedIn: true);
    addTearDown(account.dispose);
    await tester.pumpWidget(app(account, FakeCommutesRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Поездки'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abay → Satpayev'));
    await tester.pumpAndSettle();
    expect(find.text('Сатпаева'), findsOneWidget);
    await tester.tap(find.text('Редактировать'));
    await tester.pumpAndSettle();
    final save = find.text('Сохранить поездку');
    await tester.scrollUntilVisible(
      save,
      130,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Поездка'), findsOneWidget);
    await tester.ensureVisible(find.text('Удалить поездку'));
    await tester.tap(find.text('Удалить поездку'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(find.text('Редактировать'), findsOneWidget);
    await tester.ensureVisible(find.text('Удалить поездку'));
    await tester.tap(find.text('Удалить поездку'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Удалить'));
    await tester.pumpAndSettle();
    expect(
      find.text('У вас пока нет поездок. Добавьте первую.'),
      findsOneWidget,
    );
  });
  testWidgets('form Back asks only after an edit', (tester) async {
    final account = AccountNotifier(TestAccountRepository(), signedIn: true);
    addTearDown(account.dispose);
    await tester.pumpWidget(app(account, FakeCommutesRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Поездки'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Новая поездка'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Отменить изменения?'), findsNothing);
    await tester.tap(find.text('Новая поездка'));
    await tester.pumpAndSettle();
    final days = find.widgetWithText(FilterChip, 'Пн');
    await tester.tap(days);
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Отменить изменения?'), findsOneWidget);
    await tester.tap(find.text('Отменить изменения'));
    await tester.pumpAndSettle();
    expect(find.text('Мои поездки'), findsOneWidget);
  });
  testWidgets(
    'return trip saves a new plan with reversed points and its own time',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(700, 1050);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final account = AccountNotifier(TestAccountRepository(), signedIn: true);
      final repository = FakeCommutesRepository();
      addTearDown(account.dispose);
      await tester.pumpWidget(app(account, repository));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Поездки'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Abay → Satpayev'));
      await tester.pumpAndSettle();

      expect(find.text('Маршрут на карте'), findsOneWidget);
      await tester.ensureVisible(find.text('Запланировать обратно'));
      await tester.tap(find.text('Запланировать обратно'));
      await tester.pumpAndSettle();
      expect(find.text('Обратная поездка'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Сатпаева')).dy,
        lessThan(tester.getTopLeft(find.text('Абай')).dy),
      );
      final arrival = find.descendant(
        of: find.byType(CommuteFormScreen),
        matching: find.widgetWithText(TextFormField, 'Желаемое прибытие'),
      );
      expect(tester.widget<TextFormField>(arrival).controller?.text, isEmpty);
      await tester.enterText(arrival, '17:30');
      final save = find.text('Сохранить поездку');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      final plans = await repository.getAll();
      final original = FakeCommutesRepository.sample;
      expect(plans, hasLength(2));
      expect(await repository.getById(original.id), same(original));
      final returned = plans.singleWhere((plan) => plan.id != original.id);
      expect(returned.originPlaceKey, original.destinationPlaceKey);
      expect(returned.destinationPlaceKey, original.originPlaceKey);
      expect(returned.arrivalTime, '17:30');
    },
  );
  testWidgets('a newly selected endpoint clears the form validation error', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(700, 1050);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final account = AccountNotifier(TestAccountRepository(), signedIn: true);
    addTearDown(account.dispose);
    await tester.pumpWidget(app(account, FakeCommutesRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Абай'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Запланировать поездку отсюда'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выбрать место'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Satpayev');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сатпаева'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выбрать место'));
    await tester.pumpAndSettle();
    expect(find.text('Сатпаева'), findsOneWidget);
    expect(find.text('Выберите место'), findsNothing);
  });
  testWidgets(
    'deleted commute detail provides an explicit way back to the list',
    (tester) async {
      final account = AccountNotifier(TestAccountRepository(), signedIn: true);
      addTearDown(account.dispose);
      final commutes = FakeCommutesRepository();
      await tester.pumpWidget(app(account, commutes));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Поездки'));
      await tester.pumpAndSettle();
      await commutes.delete('demo');
      await tester.tap(find.text('Abay → Satpayev'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Запись больше недоступна'), findsOneWidget);
      await tester.tap(find.text('К списку'));
      await tester.pumpAndSettle();
      expect(find.text('Мои поездки'), findsOneWidget);
    },
  );
}

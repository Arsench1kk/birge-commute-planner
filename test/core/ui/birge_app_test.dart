import 'package:birge_commute_planner/core/api/api_exception.dart';
import 'package:birge_commute_planner/core/ui/birge_app.dart';
import 'package:birge_commute_planner/features/account/account_notifier.dart';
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
}

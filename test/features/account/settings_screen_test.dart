import 'package:birge_commute_planner/core/api/api_exception.dart';
import 'package:birge_commute_planner/features/account/account_notifier.dart';
import 'package:birge_commute_planner/features/account/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'test_account_repository.dart';

void main() {
  late TestAccountRepository repository;
  late AccountNotifier account;

  setUp(() {
    repository = TestAccountRepository()..signedIn = true;
    account = AccountNotifier(repository, signedIn: true);
  });

  tearDown(() => account.dispose());

  Future<void> showSettings(WidgetTester tester) => tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: account,
      child: const MaterialApp(home: Scaffold(body: SettingsScreen())),
    ),
  );

  testWidgets('dark theme switch saves the preference', (tester) async {
    await showSettings(tester);
    await tester.tap(find.text('Тёмная тема'));
    await tester.pumpAndSettle();
    expect(account.settings.dark, isTrue);
    expect(repository.settings.dark, isTrue);
  });

  testWidgets('sign out asks first and keeps the session on cancel', (
    tester,
  ) async {
    await showSettings(tester);
    final signOut = find.widgetWithText(OutlinedButton, 'Выйти');
    await tester.ensureVisible(signOut);
    await tester.tap(signOut);
    await tester.pumpAndSettle();
    expect(find.text('Выйти из аккаунта?'), findsOneWidget);

    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(account.signedIn, isTrue);
    expect(repository.signedIn, isTrue);

    await tester.tap(signOut);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Выйти'));
    await tester.pumpAndSettle();
    expect(account.signedIn, isFalse);
    expect(repository.signedIn, isFalse);
  });

  testWidgets('a failed save shows the storage message', (tester) async {
    repository.nextError = const StorageException();
    await showSettings(tester);
    await tester.tap(find.text('Тёмная тема'));
    await tester.pumpAndSettle();
    expect(
      find.text('Не удалось прочитать или сохранить данные на устройстве.'),
      findsOneWidget,
    );
    expect(account.settings.dark, isFalse);
  });
}

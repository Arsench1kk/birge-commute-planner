import 'package:birge_commute_planner/core/api/api_exception.dart';
import 'package:birge_commute_planner/features/account/account_notifier.dart';
import 'package:birge_commute_planner/features/account/account_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_account_repository.dart';

void main() {
  test('account settings round-trip nullable photo', () {
    final value = AccountSettings.fromJson({
      'dark': true,
      'query': 'Abay',
      'photoPath': null,
    });
    expect(value.photoPath, isNull);
    expect(value.toJson(), {'dark': true, 'query': 'Abay', 'photoPath': null});
  });

  test('account settings rejects the wrong theme type', () {
    expect(
      () => AccountSettings.fromJson({'dark': 1, 'query': 'Abay'}),
      throwsFormatException,
    );
  });

  test('account loads preferences and updates them after saving', () async {
    final repository = TestAccountRepository();
    final state = AccountNotifier(repository, signedIn: false);
    addTearDown(state.dispose);
    expect(state.settings.query, 'Abay');
    await state.setQuery('Satpayev');
    await state.setDark(true);
    expect(state.settings.dark, isTrue);
    expect(repository.settings.query, 'Satpayev');
  });

  test('account exposes connection failure and allows retry', () async {
    final repository = TestAccountRepository()
      ..nextError = const NoConnectionException();
    final state = AccountNotifier(repository, signedIn: false);
    addTearDown(state.dispose);
    await state.signIn('commute@example.com', 'birge2026');
    expect(state.signedIn, isFalse);
    expect(state.error, isA<NoConnectionException>());
    await state.signIn('commute@example.com', 'birge2026');
    expect(state.signedIn, isTrue);
    await state.sessionExpired();
    expect(repository.signedIn, isFalse);
    expect(state.error, isA<UnauthorizedException>());
  });
}

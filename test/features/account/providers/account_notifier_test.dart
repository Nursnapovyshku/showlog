import 'package:showlog/core/storage/memory_secure_store.dart';
import 'package:showlog/core/storage/storage_keys.dart';
import 'package:showlog/features/account/models/session.dart';
import 'package:showlog/features/account/providers/account_notifier.dart';
import 'package:showlog/features/account/repositories/fake_auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MemorySecureStore store;
  late AccountNotifier account;

  setUp(() {
    store = MemorySecureStore();
    account = AccountNotifier(FakeAuthRepository(), store);
  });

  test('sign in with the demo account stores the token', () async {
    final ok = await account.signIn(
      FakeAuthRepository.demoEmail,
      FakeAuthRepository.demoPassword,
    );
    expect(ok, isTrue);
    expect(account.isSignedIn, isTrue);
    expect(await store.read(StorageKeys.token), isNotNull);
  });

  test('wrong password → error message, no token', () async {
    final ok = await account.signIn(FakeAuthRepository.demoEmail, 'wrong-pass');
    expect(ok, isFalse);
    expect(account.error, 'Wrong email or password');
    expect(await store.read(StorageKeys.token), isNull);
  });

  test('restore opens signed in; sign out deletes the token', () async {
    await store.write(StorageKeys.token, 'saved');
    await account.restore();
    expect(account.isSignedIn, isTrue);

    await account.signOut();
    expect(account.isSignedIn, isFalse);
    expect(await store.read(StorageKeys.token), isNull);
  });

  test('Session round-trips through JSON', () {
    const session = Session(email: 'a@b.c', token: 't');
    expect(Session.fromJson(session.toJson()).toJson(), session.toJson());
    expect(session.displayName, 'a');
  });
}

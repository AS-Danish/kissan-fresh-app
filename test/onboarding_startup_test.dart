import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kissanfresh/features/account/data/user_service.dart';
import 'package:kissanfresh/features/account/domain/user_model.dart';
import 'package:kissanfresh/features/auth/application/auth_controller.dart';
import 'package:kissanfresh/features/auth/data/auth_service.dart';

void main() {
  test('startup waits for the signed-in user’s onboarding status', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final completedProfile = UserModel(
      id: 'user-id',
      name: 'Test User',
      phoneNumber: '',
      role: 'user',
      onboardingCompleted: true,
      createdAt: DateTime(2026),
    );
    for (final profile in [null, completedProfile]) {
      final profiles = _PendingUserService();
      final controller = container.read(
        Provider((ref) {
          final controller = AuthController(
            ref,
            authService: _SignedInAuthService(),
            userService: profiles,
          );
          ref.onDispose(controller.onClose);
          return controller;
        }),
      );

      bool? needsOnboarding;
      final startup = controller.needsOnboardingAtStartup().then((value) {
        needsOnboarding = value;
      });
      await Future<void>.delayed(Duration.zero);
      expect(needsOnboarding, isNull);

      profiles.result.complete(profile);
      await startup;
      expect(needsOnboarding, profile == null);
    }
  });
}

class _SignedInAuthService extends Fake implements AuthService {
  @override
  User get currentUser => _User();
}

class _User extends Fake implements User {
  @override
  String get uid => 'user-id';
}

class _PendingUserService extends Fake implements UserService {
  final result = Completer<UserModel?>();

  @override
  Future<UserModel?> getUser(String uid) {
    expect(uid, 'user-id');
    return result.future;
  }
}

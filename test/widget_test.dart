import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:growthx/core/router/app_shell.dart';
import 'package:growthx/features/auth/data/models/login_request.dart';
import 'package:growthx/features/auth/data/models/login_response.dart';
import 'package:growthx/features/auth/data/repositories/auth_repository.dart';
import 'package:growthx/features/auth/presentation/auth_provider.dart';
import 'package:growthx/features/auth/presentation/login_screen.dart';

class _RejectingRepository extends AuthRepository {
  @override
  Future<LoginResponse> login(LoginRequest request) async {
    throw Exception('Invalid email or password');
  }
}

void main() {
  testWidgets('a wrong password shows an error and does not open the app',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_RejectingRepository()),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'a@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong-password');
    await tester.ensureVisible(find.text('Log in'));
    await tester.tap(find.text('Log in'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Invalid email or password'), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
  });
}

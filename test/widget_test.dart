import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:samaj_app/core/auth/auth_provider.dart';
import 'package:samaj_app/core/network/api_client.dart';
import 'package:samaj_app/features/auth/presentation/status_screen.dart';
import 'package:samaj_app/features/home/presentation/home_screen.dart';
import 'package:samaj_app/main.dart';
import 'package:samaj_app/shared/widgets/gujarati_text_field.dart';

class _FakeAuthNotifier extends AuthNotifier {
  _FakeAuthNotifier(AuthState initial) : super(ApiClient()) {
    state = initial;
  }
}

void main() {
  testWidgets('TC-AUTH-01 & TC-LNG-02: Login header and language switch',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SamajApp()));
    await tester.pumpAndSettle();

    expect(find.text('52/22 Kadva Patel'), findsOneWidget);
    expect(find.text('OTP મોકલો'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(find.text('Send OTP'), findsOneWidget);
  });

  testWidgets('TC-LNG-06: Email/UPI/password fields never transliterate',
      (tester) async {
    final controller = TextEditingController();
    var fetcherCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GujaratiTextField(
            controller: controller,
            labelText: 'Email',
            fieldType: TransliterationFieldType.email,
            transliterateFetcher: (_) async {
              fetcherCalled = true;
              return ['ઈમેલ'];
            },
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'test@example.com');
    await tester.pump();

    expect(fetcherCalled, isFalse);
  });

  testWidgets('TC-ROL-05: Admin menu visible only for admin roles',
      (tester) async {
    // Member role -> Admin button hidden
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          authProvider.overrideWith((_) => _FakeAuthNotifier(const AuthState(
                isAuthenticated: true,
                status: MemberStatus.approved,
                highestRole: 'Member',
              ))),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    expect(find.text('એડમિન'), findsNothing);

    // CityAdmin role -> Admin button visible
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          authProvider.overrideWith((_) => _FakeAuthNotifier(const AuthState(
                isAuthenticated: true,
                status: MemberStatus.approved,
                highestRole: 'CityAdmin',
              ))),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    expect(find.text('એડમિન'), findsOneWidget);
  });

  testWidgets('AUTH-06: Status screen displays Pending and Rejected reasons',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith((_) => _FakeAuthNotifier(const AuthState(
                isAuthenticated: true,
                status: MemberStatus.rejected,
                statusReason: 'Incomplete village details',
              ))),
        ],
        child: const MaterialApp(home: StatusScreen()),
      ),
    );

    expect(find.text('નામંજૂર (Rejected)'), findsOneWidget);
    expect(find.textContaining('Incomplete village details'), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop_bloc/core/widgets/otp_input.dart';
import 'package:shop_bloc/core/widgets/pin_pad.dart';
import 'package:shop_bloc/data/repositories/mock_auth_repository.dart';
import 'package:shop_bloc/features/checkout/view_model/pin_view_model.dart';
import 'package:shop_bloc/features/otp/view_model/otp_view_model.dart';

void main() {
  group('OtpViewModel', () {
    test('sends code, rejects wrong code, accepts right code', () async {
      final vm = OtpViewModel(MockAuthRepository(), 'new@user.com');
      await vm.stream.firstWhere((s) => s.status == OtpStatus.codeSent);
      expect(vm.state.secondsLeft, OtpViewModel.resendSeconds);

      await vm.verify('0000');
      expect(vm.state.status, OtpStatus.codeSent);
      expect(vm.state.errorCount, 1);
      expect(vm.state.message, isNotNull);

      await vm.verify(MockAuthRepository.demoOtp);
      expect(vm.state.status, OtpStatus.verified);
      await vm.close();
    });

    test('fails to send for an existing email', () async {
      final vm = OtpViewModel(MockAuthRepository(), 'demo@shop.com');
      await vm.stream.firstWhere((s) => s.status == OtpStatus.sendFailed);
      expect(vm.state.message, contains('already exists'));
      await vm.close();
    });
  });

  group('PinViewModel', () {
    test('locks after 3 wrong PINs', () async {
      final vm = PinViewModel(MockAuthRepository());
      await vm.verify('1111');
      await vm.verify('2222');
      expect(vm.state.attemptsLeft, 1);
      expect(vm.state.status, PinStatus.idle);
      await vm.verify('3333');
      expect(vm.state.status, PinStatus.locked);
      await vm.close();
    });

    test('succeeds with the right PIN', () async {
      final vm = PinViewModel(MockAuthRepository());
      await vm.verify(MockAuthRepository.demoPin);
      expect(vm.state.status, PinStatus.success);
      await vm.close();
    });
  });

  testWidgets('OtpInput: pasted text keeps digits only and completes', (
    tester,
  ) async {
    String? completed;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: OtpInput(onCompleted: (c) => completed = c)),
      ),
    );
    // Like pasting "Code: 12-34 thanks" from an SMS.
    await tester.enterText(find.byType(TextField), 'Code: 12-34 ok 99');
    await tester.pump();
    expect(completed, '1234');
    expect(find.text('1'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('PinPad: taps digits, backspace, completes', (tester) async {
    String? completed;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: PinPad(onCompleted: (p) => completed = p)),
      ),
    );
    for (final d in ['1', '9']) {
      await tester.tap(find.text(d));
    }
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    for (final d in ['2', '3', '4']) {
      await tester.tap(find.text(d));
    }
    await tester.pump();
    expect(completed, '1234');
  });
}

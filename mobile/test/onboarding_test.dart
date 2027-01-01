import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pam_ecommerce_mobile/app.dart';

void main() {
  testWidgets('Splash dapat dilewati dan halaman daftar dibuka', (
    tester,
  ) async {
    await tester.pumpWidget(const WfashApp());
    expect(find.byKey(const ValueKey('wfash-mascot-stage')), findsOneWidget);
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke WFASH'), findsOneWidget);
    expect(find.text('Google'), findsOneWidget);
    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Buat akun'), findsOneWidget);
  });

  testWidgets('Splash selesai otomatis menuju login', (tester) async {
    await tester.pumpWidget(const WfashApp());
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke WFASH'), findsOneWidget);
  });

  testWidgets('Login masuk bertahap setelah splash dilewati', (tester) async {
    await tester.pumpWidget(const WfashApp());
    await tester.tap(find.text('Lewati'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('wfash-mascot-stage')), findsOneWidget);
    expect(find.text('Masuk ke WFASH'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wfash-mascot-stage')), findsNothing);
    expect(find.text('Masuk ke WFASH'), findsOneWidget);
  });

  testWidgets('Splash dan login muat di layar kecil', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const WfashApp());
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke WFASH'), findsOneWidget);
  });

  testWidgets('Reduce motion langsung membuka login', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const WfashApp());
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke WFASH'), findsOneWidget);
    expect(find.byKey(const ValueKey('wfash-mascot-stage')), findsNothing);
  });

  testWidgets('Pilihan login dan pemulihan membuka dialog yang sesuai', (
    tester,
  ) async {
    await tester.pumpWidget(const WfashApp());
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();
    for (final provider in ['Google', 'Apple']) {
      await tester.ensureVisible(find.text(provider));
      await tester.tap(find.text(provider));
      await tester.pumpAndSettle();
      expect(find.text('Masuk dengan $provider'), findsOneWidget);
      await tester.tap(find.text('Kembali'));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.text('Lupa kata sandi?'));
    await tester.tap(find.text('Lupa kata sandi?'));
    await tester.pumpAndSettle();
    expect(find.text('Pemulihan kata sandi'), findsOneWidget);
    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Masukkan email yang valid'), findsOneWidget);
    expect(find.text('Minimal 6 karakter'), findsOneWidget);
  });
}

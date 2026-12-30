import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pam_ecommerce_mobile/app.dart';
import 'package:pam_ecommerce_mobile/core/motion/wfash_motion.dart';

void main() {
  testWidgets('Tekanan memakai spring dan kembali ke ukuran awal', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: MotionPress(child: Text('Tekan'))),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Tekan')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester
          .widget<ScaleTransition>(
            find.descendant(
              of: find.byType(MotionPress),
              matching: find.byType(ScaleTransition),
            ),
          )
          .scale
          .value,
      lessThan(1),
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ScaleTransition>(
            find.descendant(
              of: find.byType(MotionPress),
              matching: find.byType(ScaleTransition),
            ),
          )
          .scale
          .value,
      closeTo(1, .001),
    );
  });

  testWidgets('Angka bergulir ke nilai terbaru', (tester) async {
    final value = ValueNotifier(1);
    addTearDown(value.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<int>(
            valueListenable: value,
            builder: (_, number, _) => RollingValue(value: number),
          ),
        ),
      ),
    );
    value.value = 2;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('2'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
  });

  testWidgets(
    'Reduce Motion menonaktifkan stagger, parallax dan shared image',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(const MaterialApp(home: StudioShell()));
      await tester.pumpAndSettle();
      expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
      expect(find.byType(Flow), findsNothing);
      expect(find.byType(Hero), findsNothing);
      await tester.tap(find.text('Cari').last);
      await tester.pumpAndSettle();
      expect(find.text('Temukan koleksi'), findsOneWidget);
      expect(find.byType(Flow), findsNothing);
    },
  );
}

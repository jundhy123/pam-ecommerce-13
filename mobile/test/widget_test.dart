import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pam_ecommerce_mobile/app.dart';
import 'package:pam_ecommerce_mobile/core/theme/app_theme.dart';
import 'package:pam_ecommerce_mobile/features/catalog/presentation/pages/marketplace_screen.dart';

Future<void> openStudio(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(theme: wfashTheme(), home: const StudioShell()),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Katalog kaca tetap dapat digunakan pada layar kecil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await openStudio(tester);
    await tester.tap(find.text('Cari').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Y2K'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Y2K'));
    await tester.pumpAndSettle();
    expect(find.text('Koleksi Y2K'), findsOneWidget);
  });

  testWidgets('Pencarian membuka detail dan menambahkan ke keranjang', (
    tester,
  ) async {
    await openStudio(tester);
    await tester.tap(find.text('Cari produk atau gaya'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Chambray');
    await tester.pumpAndSettle();
    expect(find.text('Chambray Shirt'), findsOneWidget);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chambray Shirt'));
    await tester.pumpAndSettle();
    expect(find.text('Detail produk'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Ukuran · M'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Ukuran · M'), findsOneWidget);
    await tester.tap(find.text('Tambah ke keranjang'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Keranjang'));
    await tester.pumpAndSettle();
    expect(find.text('Keranjang'), findsOneWidget);
    expect(find.text('Chambray Shirt'), findsOneWidget);
    await tester.tap(find.byTooltip('Tambah Chambray Shirt'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsWidgets);
    await tester.tap(find.byTooltip('Kurangi Chambray Shirt'));
    await tester.pumpAndSettle();
  });

  testWidgets('Pilihan gaya mengganti maskot dan hasil koleksi', (
    tester,
  ) async {
    await openStudio(tester);
    await tester.tap(find.text('Cari').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Y2K'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Y2K'));
    await tester.pumpAndSettle();
    expect(find.text('Koleksi Y2K'), findsOneWidget);
    expect(
      tester.widget<StyleFeature>(find.byType(StyleFeature)).style?.name,
      'Y2K',
    );
    await tester.ensureVisible(find.text('Streetwear').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Streetwear').first);
    await tester.pumpAndSettle();
    expect(find.text('Koleksi Streetwear'), findsOneWidget);
    expect(
      tester.widget<StyleFeature>(find.byType(StyleFeature)).style?.name,
      'Streetwear',
    );
  });

  testWidgets('Profil membuka favorit dan pengelolaan koleksi', (tester) async {
    await openStudio(tester);
    expect(find.text('Selamat datang di WFASH'), findsOneWidget);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Favorit kamu'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kelola koleksi'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Kelola koleksi'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Tambah kategori'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });
}

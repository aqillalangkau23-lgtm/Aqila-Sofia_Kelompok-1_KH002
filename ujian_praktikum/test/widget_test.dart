import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ujian_praktikum/gen_l10n/app_localizations.dart';
import 'package:ujian_praktikum/main.dart';
import 'package:ujian_praktikum/models/lost_item.dart';

void main() {
  // 1. Unit Test Model (LostItem.fromJson)
  test('Unit Test 1: LostItem.fromJson konversi data JSON', () {
    final json = {'id': 1, 'title': 'Dompet Coklat', 'body': 'Tertinggal di Lab 1'};
    final item = LostItem.fromJson(json);

    expect(item.id, 1);
    expect(item.itemName, 'Dompet Coklat');
    expect(item.description, 'Tertinggal di Lab 1');
    expect(item.isClaimed, false);
  });

  // 2. Unit Test Logika Status Klaim
  test('Unit Test 2: Hitung jumlah barang Claimed vs Unclaimed', () {
    final items = [
      LostItem(id: 1, itemName: 'Kunci Motor', description: 'Di parkiran', isClaimed: false),
      LostItem(id: 2, itemName: 'Botol Minum', description: 'Di kelas', isClaimed: true),
    ];

    items[0].isClaimed = true;
    final claimedCount = items.where((i) => i.isClaimed).length;

    expect(claimedCount, 2);
  });

  // 3. Widget Test Antarmuka
  testWidgets('Widget Test 3: Judul AppBar memuat 3DigitNIM dan tombol tambah tampil', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomePage(
          onToggleTheme: () {},
          onChangeLocale: (_) {},
          isDarkMode: false,
          currentLocale: const Locale('id'),
        ),
      ),
    );

    await tester.pump();

    final threeDigitNim = studentNim.length >= 3 ? studentNim.substring(studentNim.length - 3) : studentNim;
    expect(find.textContaining(threeDigitNim), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}

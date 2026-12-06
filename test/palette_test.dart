import 'package:flunds/theme/app_theme.dart';
import 'package:flunds/widgets/flunds_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('kontras warna (WCAG AA 4,5:1)', () {
    for (final entry in {'terang': FlundsPalette.light, 'gelap': FlundsPalette.dark}.entries) {
      final pal = entry.value;

      test('teks status terbaca pada latar lembutnya, mode ${entry.key}', () {
        expect(contrast(pal.income, pal.incomeSoft), greaterThanOrEqualTo(4.5));
        expect(contrast(pal.expense, pal.expenseSoft), greaterThanOrEqualTo(4.5));
        expect(contrast(pal.warning, pal.warningSoft), greaterThanOrEqualTo(4.5));
        expect(contrast(pal.primary, pal.primarySoft), greaterThanOrEqualTo(4.5));
        expect(contrast(pal.info, pal.infoSoft), greaterThanOrEqualTo(4.5));
      });

      test('teks utama dan tombol aksen terbaca, mode ${entry.key}', () {
        expect(contrast(pal.text, pal.bg), greaterThanOrEqualTo(4.5));
        expect(contrast(pal.muted, pal.bg), greaterThanOrEqualTo(4.5));
        expect(contrast(pal.onAccent, pal.accent), greaterThanOrEqualTo(4.5));
        expect(contrast(pal.onPrimary, pal.primary), greaterThanOrEqualTo(4.5));
      });
    }
  });

  group('FlundsPalette.tone', () {
    test('tidak mengubah warna di mode terang', () {
      const color = Color(0xFF1B5E4F);
      expect(FlundsPalette.light.tone(color), color);
    });

    test('mencerahkan warna gelap di mode gelap', () {
      final toned = FlundsPalette.dark.tone(const Color(0xFF1B5E4F));
      expect(HSLColor.fromColor(toned).lightness, greaterThanOrEqualTo(0.6));
      expect(contrast(toned, FlundsPalette.dark.surface), greaterThanOrEqualTo(3));
    });

    test('membiarkan warna yang sudah terang', () {
      const color = Color(0xFFF2F2F2);
      expect(FlundsPalette.dark.tone(color), color);
    });
  });

  testWidgets('FlundsMark mengikuti ukuran yang diminta', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Center(child: FlundsMark(size: 60))),
    );
    expect(tester.getSize(find.byType(FlundsMark)), const Size(60, 60));
  });
}

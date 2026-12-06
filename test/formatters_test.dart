import 'package:flunds/utils/formatters.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('groupThousands', () {
    test('memberi titik pemisah ribuan', () {
      expect(groupThousands(0), '0');
      expect(groupThousands(999), '999');
      expect(groupThousands(1500000), '1.500.000');
    });

    test('mempertahankan tanda negatif', () {
      expect(groupThousands(-2500), '-2.500');
    });
  });

  group('formatRupiah', () {
    test('menulis nominal lengkap', () {
      final result = formatRupiah(1500000).replaceAll(RegExp(r'\s'), '');
      expect(result, 'Rp1.500.000');
    });
  });

  group('formatRupiahCompact', () {
    test('menyingkat jutaan dan ribuan', () {
      expect(formatRupiahCompact(1500000), 'Rp1,5jt');
      expect(formatRupiahCompact(2000000), 'Rp2jt');
      expect(formatRupiahCompact(2500), 'Rp2,5rb');
      expect(formatRupiahCompact(999), 'Rp999');
    });

    test('menangani nilai negatif dan pembulatan ke satu juta', () {
      expect(formatRupiahCompact(-1500000), '-Rp1,5jt');
      expect(formatRupiahCompact(999999), 'Rp1jt');
    });
  });

  group('tanggal', () {
    test('formatDateGroup memakai Hari ini dan Kemarin', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      expect(formatDateGroup(today), 'Hari ini');
      expect(formatDateGroup(DateTime(today.year, today.month, today.day - 1)), 'Kemarin');
    });

    test('formatDateGroup menulis nama hari untuk tanggal lama', () {
      expect(formatDateGroup(DateTime(2020, 1, 6)), 'Senin, 6 Januari 2020');
    });

    test('formatDateRelative menghitung selisih hari', () {
      final now = DateTime.now();
      DateTime offset(int days) => DateTime(now.year, now.month, now.day + days);
      expect(formatDateRelative(offset(0)), 'Hari ini');
      expect(formatDateRelative(offset(1)), 'Besok');
      expect(formatDateRelative(offset(3)), '3 hari lagi');
      expect(formatDateRelative(offset(-2)), 'Terlambat 2 hari');
    });
  });

  group('AmountInputFormatter', () {
    final formatter = AmountInputFormatter();

    TextEditingValue type(String text) {
      return formatter.formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text));
    }

    test('memformat angka dengan titik ribuan', () {
      expect(type('1500000').text, '1.500.000');
    });

    test('membuang karakter selain angka', () {
      expect(type('ab12').text, '12');
      expect(type('abc').text, '');
    });

    test('menolak input lebih dari batas digit', () {
      const old = TextEditingValue(text: '999.999.999.999');
      final result = formatter.formatEditUpdate(old, const TextEditingValue(text: '9999999999999'));
      expect(result.text, old.text);
    });
  });
}

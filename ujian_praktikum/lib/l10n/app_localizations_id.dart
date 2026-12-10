// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Barang Hilang & Ditemukan';

  @override
  String get addItem => 'Lapor Barang';

  @override
  String get delete => 'Hapus';

  @override
  String get itemName => 'Nama Barang';

  @override
  String get description => 'Deskripsi';

  @override
  String get category => 'Kategori';

  @override
  String get lost => 'Hilang';

  @override
  String get found => 'Ditemukan';

  @override
  String get status => 'Status';

  @override
  String get claimed => 'Sudah Diambil';

  @override
  String get unclaimed => 'Belum Diambil';

  @override
  String get location => 'Lokasi';

  @override
  String get darkMode => 'Mode Gelap';

  @override
  String get enterItemName => 'Masukkan nama barang';

  @override
  String get enterDescription => 'Masukkan deskripsi barang';
}

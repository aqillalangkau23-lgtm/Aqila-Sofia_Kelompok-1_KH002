// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Lost & Found Items';

  @override
  String get addItem => 'Report Item';

  @override
  String get delete => 'Delete';

  @override
  String get itemName => 'Item Name';

  @override
  String get description => 'Description';

  @override
  String get category => 'Category';

  @override
  String get lost => 'Lost';

  @override
  String get found => 'Found';

  @override
  String get status => 'Status';

  @override
  String get claimed => 'Claimed';

  @override
  String get unclaimed => 'Unclaimed';

  @override
  String get location => 'Location';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get enterItemName => 'Enter item name';

  @override
  String get enterDescription => 'Enter item description';
}

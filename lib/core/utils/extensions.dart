// lib/core/utils/extensions.dart
import 'package:intl/intl.dart';

extension StringExt on String {
  String get capitalize => isEmpty ? '' : '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  String get titleCase  => split(' ').map((w) => w.capitalize).join(' ');
  bool get isValidMobile => RegExp(r'^\d{10,15}$').hasMatch(this);
  bool get isValidEmail  => RegExp(r'^[\w\-.]+@[\w\-]+\.[a-z]{2,}$').hasMatch(this);
}

extension DateExt on DateTime {
  String get displayDate    => DateFormat('dd MMM yyyy').format(this);
  String get displayTime    => DateFormat('hh:mm a').format(this);
  String get displayDateTime=> DateFormat('dd MMM yyyy, hh:mm a').format(this);
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }
}

extension CurrencyExt on num {
  String get inr => '₹${toStringAsFixed(0)}';
  String get inrDecimal => '₹${toStringAsFixed(2)}';
}

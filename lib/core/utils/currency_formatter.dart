import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _inrFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _inrCompactFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  /// Format as standard Indian currency: e.g. ₹10,00,000.00
  static String format(num? amount) {
    if (amount == null) return '₹0.00';
    return _inrFormatter.format(amount);
  }

  /// Alias for format
  static String formatINR(num? amount) => format(amount);

  /// Format without decimal digits: e.g. ₹10,00,000
  static String formatRounded(num? amount) {
    if (amount == null) return '₹0';
    return _inrCompactFormatter.format(amount);
  }

  /// Format with Indian short scale notation (Lakhs, Crores)
  static String formatShort(num? amount) {
    if (amount == null || amount == 0) return '₹0';
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';

    if (abs >= 10000000) {
      return '$sign₹${(abs / 10000000).toStringAsFixed(2)} Cr';
    } else if (abs >= 100000) {
      return '$sign₹${(abs / 100000).toStringAsFixed(2)} L';
    } else if (abs >= 1000) {
      return '$sign₹${(abs / 1000).toStringAsFixed(1)} k';
    }
    return '$sign₹${abs.toStringAsFixed(0)}';
  }
}

class AppDateFormatter {
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _isoDateFormat = DateFormat('yyyy-MM-dd');

  static String formatDate(dynamic date) {
    if (date == null) return '-';
    if (date is String) {
      final parsed = DateTime.tryParse(date);
      if (parsed == null) return date;
      return _dateFormat.format(parsed.toLocal());
    }
    if (date is DateTime) {
      return _dateFormat.format(date.toLocal());
    }
    return date.toString();
  }

  static String formatDateTime(dynamic date) {
    if (date == null) return '-';
    if (date is String) {
      final parsed = DateTime.tryParse(date);
      if (parsed == null) return date;
      return _dateTimeFormat.format(parsed.toLocal());
    }
    if (date is DateTime) {
      return _dateTimeFormat.format(date.toLocal());
    }
    return date.toString();
  }

  static String toIsoDate(DateTime date) {
    return _isoDateFormat.format(date);
  }
}

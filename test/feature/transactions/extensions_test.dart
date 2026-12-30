import 'package:flutter_test/flutter_test.dart';
import 'package:moneymanager/common/date_time_utils.dart';
import 'package:moneymanager/domain/currency.dart';
import 'package:moneymanager/domain/transaction.dart';
import 'package:moneymanager/domain/transaction_category.dart';
import 'package:moneymanager/domain/transaction_type.dart';
import 'package:moneymanager/domain/transaction_type_filter.dart';
import 'package:moneymanager/feature/transactions/domain/transaction_range_filter.dart';
import 'package:moneymanager/feature/transactions/extensions.dart';

void main() {
  group('getFromTimestamp()', () {
    test('Should return the correct timestamp', () {
      final date = DateTime.utc(2024, 10, 5, 3, 50);

      final fromDay = DateTime.utc(2024, 10, 5, 0, 0);
      final fromWeek = DateTime.utc(2024, 9, 29, 0, 0);
      final fromMonth = DateTime.utc(2024, 10, 1, 0, 0);
      final fromYear = DateTime.utc(2024, 1, 1, 0, 0);

      expect(TransactionRangeFilter.day.getFromTimestamp(date), equals(fromDay.millisecondsSinceEpoch));
      expect(TransactionRangeFilter.week.getFromTimestamp(date), equals(fromWeek.millisecondsSinceEpoch));
      expect(TransactionRangeFilter.month.getFromTimestamp(date), equals(fromMonth.millisecondsSinceEpoch));
      expect(TransactionRangeFilter.year.getFromTimestamp(date), equals(fromYear.millisecondsSinceEpoch));
    });
  });

  group('getFormattedDates()', () {
    test('Should return the first and the last date of the range', () {
      final now = DateTime(2026, 12, 31, 3, 50);

      expect(TransactionRangeFilter.day.getFormattedDates(now), 'Dec 31');
      expect(TransactionRangeFilter.week.getFormattedDates(now), 'Dec 27 - Jan 2');
      expect(TransactionRangeFilter.month.getFormattedDates(now), 'Dec 1-31');
      expect(TransactionRangeFilter.year.getFormattedDates(now), 'Jan 1 - Dec 31');
    });

    test('Should not stop at now', () {
      final now = DateTime(2024, 2, 10);

      expect(TransactionRangeFilter.month.getFormattedDates(now), 'Feb 1-29');
      expect(TransactionRangeFilter.year.getFormattedDates(now), 'Jan 1 - Dec 31');
    });
  });

  group('calculateAmount()', () {
    final income = _createTransaction(TransactionType.income, 10000);
    final expense = _createTransaction(TransactionType.expense, 5000);

    test('Should subtract expenses from income when showing all', () {
      expect(calculateAmount([income, expense], TransactionTypeFilter.all), 5000);
      expect(calculateAmount([expense], TransactionTypeFilter.all), -5000);
    });

    test('Should be positive when showing only expenses', () {
      expect(calculateAmount([expense, expense], TransactionTypeFilter.expenses), 10000);
    });

    test('Should be positive when showing only income', () {
      expect(calculateAmount([income, income], TransactionTypeFilter.income), 20000);
    });
  });
}

Transaction _createTransaction(TransactionType type, double amount) {
  return Transaction(
    id: 0,
    createTimestamp: 0,
    type: type,
    category: TransactionCategory(
      id: 0,
      createTimestamp: 0,
      type: type,
      title: '',
      emoji: '',
      archived: false,
    ),
    currency: const Currency(code: '', name: '', symbol: '', emoji: ''),
    amount: amount,
    note: null,
  );
}

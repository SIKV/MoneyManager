import 'package:flutter/widgets.dart';
import 'package:jiffy/jiffy.dart';
import 'package:moneymanager/common/date_time_utils.dart';
import 'package:moneymanager/domain/transaction_type.dart';
import 'package:moneymanager/domain/transaction_type_filter.dart';

import '../../domain/transaction.dart';
import '../../l10n/app_localizations.dart';
import 'domain/transaction_range_filter.dart';

/// Expenses are subtracted only when they are shown together with income.
/// On their own they add up to a positive amount.
double calculateAmount(List<Transaction> transactions, TransactionTypeFilter typeFilter) {
  return transactions.fold(0.0, (previousValue, element) {
    double amount = element.amount;
    if (typeFilter == TransactionTypeFilter.all && element.type == TransactionType.expense) {
      amount = -amount;
    }
    return previousValue + amount;
  });
}

String getFilterTitle(BuildContext context, TransactionRangeFilter range, TransactionTypeFilter type) {
  String title = range.getTitle(context);
  switch (type) {
    case TransactionTypeFilter.income:
      return '$title ${AppLocalizations.of(context)!.lIncome}';
    case TransactionTypeFilter.expenses:
      return '$title ${AppLocalizations.of(context)!.lExpenses}';
    case TransactionTypeFilter.all:
      return title;
  }
}

extension TransactionRangeFilterExtensions on TransactionRangeFilter {
  String getTitle(BuildContext context) {
    switch (this) {
      case TransactionRangeFilter.day:
        return AppLocalizations.of(context)!.thisDay;
      case TransactionRangeFilter.week:
        return AppLocalizations.of(context)!.thisWeek;
      case TransactionRangeFilter.month:
        return AppLocalizations.of(context)!.thisMonth;
      case TransactionRangeFilter.year:
        return AppLocalizations.of(context)!.thisYear;
    }
  }

  /// The first and the last date of the range that [now] is in.
  String getFormattedDates(DateTime now) {
    final unit = switch (this) {
      TransactionRangeFilter.day => Unit.day,
      TransactionRangeFilter.week => Unit.week,
      TransactionRangeFilter.month => Unit.month,
      TransactionRangeFilter.year => Unit.year,
    };
    final from = DateTime.fromMillisecondsSinceEpoch(getFromTimestamp(now));
    final to = Jiffy.parseFromDateTime(now).endOf(unit).dateTime;
    return formatDateRange(from, to);
  }

  int getFromTimestamp(DateTime now) {
    switch (this) {
      case TransactionRangeFilter.day:
        return Jiffy
            .parseFromDateTime(now)
            .startOf(Unit.day)
            .millisecondsSinceEpoch;
      case TransactionRangeFilter.week:
        return Jiffy
            .parseFromDateTime(now)
            .startOf(Unit.week)
            .millisecondsSinceEpoch;
      case TransactionRangeFilter.month:
        return Jiffy
            .parseFromDateTime(now)
            .startOf(Unit.month)
            .millisecondsSinceEpoch;
      case TransactionRangeFilter.year:
        return Jiffy
            .parseFromDateTime(now)
            .startOf(Unit.year)
            .millisecondsSinceEpoch;
    }
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneymanager/feature/transactions/controller/header_controller.dart';
import 'package:moneymanager/feature/transactions/domain/header_state.dart';
import 'package:moneymanager/feature/transactions/provider/transactions_list_provider.dart';
import 'package:moneymanager/feature/transactions/transactions_page.dart';
import 'package:moneymanager/l10n/app_localizations.dart';
import 'package:moneymanager/local_preferences.dart';
import 'package:moneymanager/navigation/routes.dart';
import 'package:moneymanager/theme/assets.dart';
import 'package:moneymanager/ui/widget/SvgIcon.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _LoadingHeaderController extends HeaderController {
  @override
  FutureOr<HeaderState> build() => Completer<HeaderState>().future;
}

void main() {
  Future<String?> tapHeaderIcon(WidgetTester tester, String asset) async {
    SharedPreferences.setMockInitialValues({});
    final localPreferences = LocalPreferences();
    await localPreferences.load();

    String? openedRoute;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localPreferencesProvider.overrideWithValue(localPreferences),
          headerControllerProvider.overrideWith(_LoadingHeaderController.new),
          transactionsListProvider.overrideWith((ref) => Stream.value([])),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TransactionsPage(),
          onGenerateRoute: (settings) {
            openedRoute = settings.name;
            return MaterialPageRoute(builder: (_) => const SizedBox());
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byWidgetPredicate((widget) => widget is SvgIcon && widget.asset == asset));
    await tester.pumpAndSettle();

    return openedRoute;
  }

  testWidgets('Tapping the search button opens the search page', (tester) async {
    expect(await tapHeaderIcon(tester, Assets.search), AppRoutes.search);
  });

  testWidgets('Tapping the filters button opens the filters modal', (tester) async {
    expect(await tapHeaderIcon(tester, Assets.filters), AppRoutes.transactionsFiltersModal);
  });
}

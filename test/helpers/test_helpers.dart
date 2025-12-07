import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aplicacao_cripto/models/criptomoeda.dart';
import 'package:aplicacao_cripto/models/dado_historico.dart';

/// Helper class for creating test data
class TestData {
  /// Creates a Bitcoin test instance
  static Criptomoeda createBitcoin() {
    return Criptomoeda(
      id: 'bitcoin',
      nome: 'Bitcoin',
      simbolo: 'BTC',
      icone: Icons.currency_bitcoin,
      cor: Colors.orange,
    );
  }

  /// Creates an Ethereum test instance
  static Criptomoeda createEthereum() {
    return Criptomoeda(
      id: 'ethereum',
      nome: 'Ethereum',
      simbolo: 'ETH',
      icone: Icons.diamond,
      cor: Colors.purple,
    );
  }

  /// Creates a USD Moeda instance
  static Moeda createUSD() {
    return Moeda(
      codigo: 'usd',
      nome: 'Dólar Americano',
      simbolo: '\$',
    );
  }

  /// Creates a BRL Moeda instance
  static Moeda createBRL() {
    return Moeda(
      codigo: 'brl',
      nome: 'Real Brasileiro',
      simbolo: 'R\$',
    );
  }

  /// Creates mock historical data
  static List<DadoHistorico> createMockHistoricalData({
    int days = 30,
    double startPrice = 50000.0,
    double variance = 5000.0,
  }) {
    final now = DateTime.now();
    final data = <DadoHistorico>[];

    for (int i = 0; i < days; i++) {
      final date = now.subtract(Duration(days: days - i));
      final price = startPrice + (variance * (i / days - 0.5));
      data.add(DadoHistorico(data: date, preco: price));
    }

    return data;
  }

  /// Creates a mock API response for price
  static String createMockPriceResponse({
    String cryptoId = 'bitcoin',
    String currency = 'usd',
    double price = 50000.0,
  }) {
    return '''
    {
      "$cryptoId": {
        "$currency": $price
      }
    }
    ''';
  }

  /// Creates a mock API response for historical data
  static String createMockHistoricalResponse({
    List<List<num>>? prices,
  }) {
    prices ??= [
      [1701388800000, 50000.0],
      [1701475200000, 51000.0],
      [1701561600000, 49000.0],
    ];

    return '''
    {
      "prices": ${prices.toString()}
    }
    ''';
  }
}

/// Helper functions for widget testing
class WidgetTestHelpers {
  /// Pumps a widget wrapped in MaterialApp
  static Future<void> pumpTestWidget(
    WidgetTester tester,
    Widget widget,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: widget,
      ),
    );
  }

  /// Finds a text within a specific widget type
  static Finder findTextInWidget(Type widgetType, String text) {
    return find.descendant(
      of: find.byType(widgetType),
      matching: find.text(text),
    );
  }

  /// Waits for a future to complete during tests
  static Future<void> waitForFuture(
    WidgetTester tester, {
    Duration duration = const Duration(milliseconds: 100),
  }) async {
    await tester.pump(duration);
    await tester.pumpAndSettle();
  }

  /// Scrolls until a widget is visible
  static Future<void> scrollUntilVisible(
    WidgetTester tester, {
    required Finder item,
    required Finder scrollable,
    double delta = -200.0,
  }) async {
    await tester.dragUntilVisible(
      item,
      scrollable,
      Offset(0, delta),
    );
    await tester.pumpAndSettle();
  }
}

/// Matchers for custom assertions
class CustomMatchers {
  /// Matches if a price is formatted correctly
  static Matcher isValidPriceFormat(String currencySymbol) {
    return matches(
        RegExp(r'^' + RegExp.escape(currencySymbol) + r'\d+\.\d{2}$'));
  }

  /// Matches if a date is formatted correctly (DD/MM/YYYY)
  static Matcher isValidDateFormat() {
    return matches(RegExp(r'^\d{2}/\d{2}/\d{4}$'));
  }

  /// Matches if a value is within a percentage range
  static Matcher isWithinPercentage(num value, num percentage) {
    final delta = value * (percentage / 100);
    return inInclusiveRange(value - delta, value + delta);
  }
}

/// Mock data for testing without network calls
class MockApiResponses {
  static const String successPriceResponse = '''
  {
    "bitcoin": {
      "usd": 50000.50,
      "brl": 250000.00,
      "eur": 45000.00
    }
  }
  ''';

  static const String errorResponse = '''
  {
    "error": "Rate limit exceeded"
  }
  ''';

  static const String historicalDataResponse = '''
  {
    "prices": [
      [1701388800000, 49000.0],
      [1701475200000, 50000.0],
      [1701561600000, 51000.0],
      [1701648000000, 50500.0]
    ]
  }
  ''';
}

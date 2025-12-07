import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aplicacao_cripto/screens/tela_preco_cripto.dart';

void main() {
  group('TelaPrecoCripto Widget Tests', () {
    testWidgets('Initial UI elements are displayed',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TelaPrecoCripto()),
      );

      // Aguarda frames adicionais
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verifica elementos básicos
      expect(find.text('Atualizar'), findsOneWidget);
      expect(find.text('BTC'), findsOneWidget);
      expect(find.text('Bitcoin'), findsOneWidget);
    });

    testWidgets('Cryptocurrency selector shows Bitcoin initially',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TelaPrecoCripto()),
      );

      await tester.pump();

      // Verifica se Bitcoin está selecionado
      expect(find.text('BTC'), findsOneWidget);
      expect(find.text('Bitcoin'), findsOneWidget);
    });

    testWidgets('Currency selector shows USD initially',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TelaPrecoCripto()),
      );

      await tester.pump();

      // Verifica se USD está selecionado
      expect(find.text('USD'), findsOneWidget);
    });

    testWidgets('Investment simulator is present', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TelaPrecoCripto()),
      );

      await tester.pumpAndSettle();

      // Verifica se o título do simulador está presente
      expect(find.text('Simulador de Investimento 💰'), findsOneWidget);

      // Verifica se há um botão de seleção de data
      expect(find.byIcon(Icons.calendar_today), findsOneWidget);
    });

    testWidgets('Refresh button exists', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TelaPrecoCripto()),
      );

      await tester.pump();

      // Encontra o botão de atualizar
      expect(find.text('Atualizar'), findsOneWidget);
    });

    testWidgets('Has gradient background', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TelaPrecoCripto()),
      );

      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(Scaffold),
              matching: find.byType(Container),
            )
            .first,
      );

      expect(container.decoration, isA<BoxDecoration>());
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.gradient, isA<LinearGradient>());
    });

    testWidgets('Changing cryptocurrency updates UI',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TelaPrecoCripto()),
      );

      await tester.pump();

      // Abre o seletor de criptomoeda
      final cryptoSelector = find.ancestor(
        of: find.text('BTC'),
        matching: find.byType(GestureDetector),
      );
      await tester.tap(cryptoSelector.first);
      await tester.pumpAndSettle();

      // Seleciona Ethereum
      await tester.tap(find.text('Ethereum'));
      await tester.pumpAndSettle();

      // Verifica se a UI foi atualizada
      expect(find.text('ETH'), findsOneWidget);
      expect(find.text('Ethereum'), findsOneWidget);
    });

    testWidgets('Multiple icons exist on screen', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: TelaPrecoCripto()),
      );

      await tester.pump();

      // Verifica que há ícones (pode haver mais de um bitcoin icon)
      expect(find.byIcon(Icons.currency_bitcoin), findsWidgets);
    });
  });
}

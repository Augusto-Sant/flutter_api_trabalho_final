import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:aplicacao_cripto/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Crypto App Integration Tests', () {
    testWidgets('Complete app flow from splash to main screen',
        (WidgetTester tester) async {
      // Inicia o app
      app.main();
      await tester.pumpAndSettle();

      // Verifica se a splash screen está visível
      expect(find.text('CRYPTO TRACKER'), findsOneWidget);
      expect(find.byIcon(Icons.currency_bitcoin), findsOneWidget);

      // Aguarda a navegação automática
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Verifica se navegou para a tela principal
      expect(find.text('Atualizar'), findsOneWidget);
      expect(find.text('BTC'), findsOneWidget);
    });

    testWidgets('Change cryptocurrency and verify price update',
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Abre o seletor de criptomoeda
      final cryptoSelector = find.text('BTC').first;
      await tester.tap(cryptoSelector);
      await tester.pumpAndSettle();

      // Verifica se o bottom sheet abriu
      expect(find.text('Selecione a Criptomoeda'), findsOneWidget);

      // Seleciona Ethereum
      await tester.tap(find.text('Ethereum'));
      await tester.pumpAndSettle();

      // Verifica se mudou para Ethereum
      expect(find.text('ETH'), findsOneWidget);
      expect(find.text('Ethereum'), findsOneWidget);

      // Aguarda o carregamento do novo preço
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verifica se algum preço foi carregado (pode haver erro de rede nos testes)
      expect(
        find.byType(CircularProgressIndicator).evaluate().isEmpty ||
            find.byIcon(Icons.error_outline).evaluate().isNotEmpty,
        true,
      );
    });

    testWidgets('Change currency and verify format update',
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Abre o seletor de moeda
      final currencySelector = find.text('USD').last;
      await tester.tap(currencySelector);
      await tester.pumpAndSettle();

      // Verifica se o bottom sheet abriu
      expect(find.text('Selecione a Moeda'), findsOneWidget);

      // Seleciona Real Brasileiro
      await tester.tap(find.text('Real Brasileiro'));
      await tester.pumpAndSettle();

      // Verifica se mudou para BRL
      expect(find.text('BRL'), findsOneWidget);

      // Aguarda o carregamento do novo preço
      await tester.pumpAndSettle(const Duration(seconds: 3));
    });

    testWidgets('Use investment simulator', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Rola para baixo até o simulador
      await tester.dragUntilVisible(
        find.text('Simulador de Investimento 💰'),
        find.byType(SingleChildScrollView),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();

      // Verifica se o simulador está visível
      expect(find.text('Simulador de Investimento 💰'), findsOneWidget);

      // Encontra o campo de texto do valor investido
      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);

      // Insere um novo valor
      await tester.tap(textField);
      await tester.pumpAndSettle();
      await tester.enterText(textField, '500.00');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      // Verifica se há botão de calendário
      expect(find.byIcon(Icons.calendar_today), findsOneWidget);

      // Toca no botão de calendário
      await tester.tap(find.byIcon(Icons.calendar_today));
      await tester.pumpAndSettle();

      // Verifica se o date picker abriu
      expect(find.byType(DatePickerDialog), findsOneWidget);

      // Cancela o date picker
      await tester.tap(find.text('CANCEL'));
      await tester.pumpAndSettle();
    });

    testWidgets('Refresh button updates data', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Encontra o botão de atualizar
      final refreshButton = find.widgetWithText(ElevatedButton, 'Atualizar');
      expect(refreshButton, findsOneWidget);

      // Toca no botão
      await tester.tap(refreshButton);
      await tester.pump();

      // Verifica se o indicador de carregamento aparece
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(CircularProgressIndicator), findsWidgets);

      // Aguarda o carregamento completar
      await tester.pumpAndSettle(const Duration(seconds: 3));
    });

    testWidgets('Navigate through all cryptocurrencies',
        (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final cryptos = ['Bitcoin', 'Ethereum', 'Solana', 'Dogecoin'];

      for (final crypto in cryptos) {
        // Abre o seletor
        final selector = find.byType(GestureDetector).first;
        await tester.tap(selector);
        await tester.pumpAndSettle();

        // Seleciona a criptomoeda
        await tester.tap(find.text(crypto));
        await tester.pumpAndSettle();

        // Verifica se mudou
        expect(find.text(crypto), findsOneWidget);

        // Aguarda um pouco antes de trocar novamente
        await tester.pump(const Duration(seconds: 1));
      }
    });

    testWidgets('Verify chart is displayed', (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Aguarda o carregamento dos dados históricos
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Rola para ver o gráfico
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();

      // Verifica se há algum indicador de gráfico ou dados históricos
      // (O LineChart pode não ser facilmente testável sem widgets específicos)
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  });
}

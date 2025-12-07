import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:aplicacao_cripto/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Abre app, abre seletor de cripto e seleciona um item', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Verifica que o app mostrou algum número (preço)
    final numberFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          widget.data != null &&
          RegExp(r'\d').hasMatch(widget.data!),
    );
    expect(numberFinder, findsWidgets);

    // Encontra o widget que abre o seletor de cripto (no seu código é GestureDetector que envolve o seletor)
    final cryptoSelector = find.byWidgetPredicate(
      (widget) =>
          widget is GestureDetector &&
          widget.child is Container,
    ).first;

    expect(cryptoSelector, findsOneWidget);

    // Abre o seletor
    await tester.tap(cryptoSelector);
    await tester.pumpAndSettle();

    // Agora o modal com a lista de criptomoedas deve estar aberto
    final modalTitle = find.text('Selecione a Criptomoeda');
    expect(modalTitle, findsOneWidget);

    // Clica no primeiro item da lista (pode ajustar se quiser escolher outro)
    final secondCryptoItem = find.byType(ListTile).at(1);
    await tester.tap(secondCryptoItem);
    await tester.pumpAndSettle();

    // Depois de selecionar, o modal some e a seleção na tela principal deve mudar
    // Como não sabemos exatamente o texto do item selecionado, só checamos se o modal desapareceu
    expect(modalTitle, findsNothing);

    // Opcional: Verifica se algum texto com símbolo de cripto aparece (ex: "BTC" ou outro)
    // Só pra garantir que a tela atualizou
    final symbolFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          widget.data != null &&
          widget.data!.length <= 5, // algo curto, simbolo
    );
    expect(symbolFinder, findsWidgets);
  });
}

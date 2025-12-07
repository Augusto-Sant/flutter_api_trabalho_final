import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aplicacao_cripto/screens/tela_preco_cripto.dart';

void main() {
  testWidgets('Main screen initializes correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: TelaPrecoCripto()));

    expect(find.text('Atualizar'), findsOneWidget);
    expect(find.text('BTC'), findsOneWidget);
    expect(find.text('USD'), findsOneWidget);
  });
}

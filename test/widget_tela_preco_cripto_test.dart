import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:aplicacao_cripto/state/crypto_state.dart';
import 'package:aplicacao_cripto/screens/tela_preco_cripto.dart';

void main() {
  testWidgets('TelaPreçoCripto monta sem crash', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CryptoState(iniciarTimer: false), // <- ESSA LINHA
        child: const MaterialApp(
          home: TelaPrecoCripto(),
        ),
      ),
    );

    await tester.pump();

    expect(find.byType(TelaPrecoCripto), findsOneWidget);
  });
}


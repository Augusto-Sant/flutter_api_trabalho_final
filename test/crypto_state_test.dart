import 'package:flutter_test/flutter_test.dart';
import 'package:aplicacao_cripto/state/crypto_state.dart';
import 'package:aplicacao_cripto/models/dado_historico.dart';

void main() {
  test('calcularSimulacao funciona com valores fixos', () {
    final state = CryptoState(iniciarTimer: false); // <- AQUI

    state.setValorInvestido(100);
    state.setDataInvestimento(DateTime(2023, 1, 2));

    state.historicoPrecos.clear();
    state.historicoPrecos.addAll([
      DadoHistorico(data: DateTime(2023, 1, 1), preco: 10),
      DadoHistorico(data: DateTime(2023, 1, 10), preco: 20),
    ]);

    state.calcularSimulacao();

    expect(state.precoInicial, 10);
    expect(state.precoFinal, 20);
    expect(state.ganhoSimulado, 100);
  });
}

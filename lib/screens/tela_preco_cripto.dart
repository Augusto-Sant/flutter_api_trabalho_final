import 'package:flutter/material.dart';
import 'package:aplicacao_cripto/models/criptomoeda.dart';
import 'package:aplicacao_cripto/models/dado_historico.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:aplicacao_cripto/state/crypto_state.dart';
import 'package:aplicacao_cripto/models/moeda.dart';

class TelaPrecoCripto extends StatelessWidget {
  const TelaPrecoCripto({Key? key}) : super(key: key);

  String _formatarPreco(double preco, Moeda moedaSelecionada) {
    if (moedaSelecionada.codigo == 'jpy') {
      return '${moedaSelecionada.simbolo}${preco.toStringAsFixed(0)}';
    }
    return '${moedaSelecionada.simbolo}${preco.toStringAsFixed(2)}';
  }

  String _tempoUltimaAtualizacao(DateTime? ultimaAtualizacao) {
    if (ultimaAtualizacao == null) return '';
    final agora = DateTime.now();
    final diferenca = agora.difference(ultimaAtualizacao);

    if (diferenca.inSeconds < 60) {
      return 'há ${diferenca.inSeconds}s';
    } else {
      return 'há ${diferenca.inMinutes}m';
    }
  }

  void _mostrarSeletorCripto(BuildContext context, CryptoState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16213e),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Selecione a Criptomoeda',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: state.criptos.length,
                  itemBuilder: (context, index) {
                    final cripto = state.criptos[index];
                    return ListTile(
                      leading: Icon(cripto.icone, color: cripto.cor, size: 30),
                      title: Text(
                        cripto.nome,
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        cripto.simbolo,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      trailing: state.criptoSelecionada.id == cripto.id
                          ? const Icon(Icons.check, color: Colors.green)
                          : null,
                      onTap: () {
                        // Usa context.read para chamar o setter na CryptoState
                        final cryptoState = context.read<CryptoState>();
                        cryptoState.setCriptoSelecionada(cripto);
                        cryptoState.buscarPreco();
                        cryptoState.buscarHistoricoDePrecos();
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _mostrarSeletorMoeda(BuildContext context, CryptoState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16213e),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Selecione a Moeda',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              ...state.moedas.map((moeda) {
                return ListTile(
                  leading: Text(
                    moeda.simbolo,
                    style: const TextStyle(fontSize: 24, color: Colors.white),
                  ),
                  title: Text(
                    moeda.nome,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    moeda.codigo.toUpperCase(),
                    style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: state.moedaSelecionada.codigo == moeda.codigo
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
                  onTap: () {
                    // Usa context.read para chamar o setter na CryptoState
                    final cryptoState = context.read<CryptoState>();
                    cryptoState.setMoedaSelecionada(moeda);
                    cryptoState.buscarPreco();
                    cryptoState.buscarHistoricoDePrecos();
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChart(CryptoState state) {
    if (state.carregandoHistorico) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(color: Colors.white54),
      );
    }

    if (state.historicoPrecos.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: const Text('Dados históricos indisponíveis.',
            style: TextStyle(color: Colors.white54)),
      );
    }

    final double minPrice = state.historicoPrecos
        .map((e) => e.preco)
        .reduce((a, b) => a < b ? a : b);
    final double maxPrice = state.historicoPrecos
        .map((e) => e.preco)
        .reduce((a, b) => a > b ? a : b);
    final double priceRange = maxPrice - minPrice;
    final double bottomMargin = priceRange * 0.1;

    final List<FlSpot> spots =
        state.historicoPrecos.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.preco);
    }).toList();

    return Container(
      height: 200,
      padding: const EdgeInsets.only(top: 20, bottom: 0, left: 10, right: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() == 0 ||
                      value.toInt() == state.historicoPrecos.length ~/ 2 ||
                      value.toInt() == state.historicoPrecos.length - 1) {
                    final DateTime date =
                        state.historicoPrecos[value.toInt()].data;
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text(
                        '${date.day}/${date.month}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 10),
                      ),
                    );
                  }
                  return Container();
                },
                interval: 1,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value == minPrice || value == maxPrice) {
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text(
                        _formatarPreco(value, state.moedaSelecionada),
                        style: TextStyle(
                          color: state.criptoSelecionada.cor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }
                  return Container();
                },
                interval: priceRange / 2,
                reservedSize: 40,
              ),
            ),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (state.historicoPrecos.length - 1).toDouble(),
          minY: minPrice - bottomMargin,
          maxY: maxPrice + bottomMargin,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: state.criptoSelecionada.cor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    state.criptoSelecionada.cor.withOpacity(0.5),
                    const Color(0xFF1a1a2e).withOpacity(0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimulator(BuildContext context, CryptoState state) {
    // Controller local é usado e inicializado com o valor do estado.
    final TextEditingController valorInvestidoController =
        TextEditingController(text: state.valorInvestido.toStringAsFixed(2));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Simulador de Investimento 💰',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: valorInvestidoController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText:
                        'Valor Investido (${state.moedaSelecionada.simbolo})',
                    labelStyle: const TextStyle(color: Colors.white70),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white30),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide:
                          BorderSide(color: state.criptoSelecionada.cor),
                    ),
                  ),
                  onSubmitted: (value) {
                    final double? parsedValue = double.tryParse(value);
                    if (parsedValue != null && parsedValue > 0) {
                      // Atualiza o estado usando context.read
                      final cryptoState = context.read<CryptoState>();
                      cryptoState.setValorInvestido(parsedValue);
                      cryptoState.calcularSimulacao();
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: () async {
                  final DateTime? dataSelecionada = await showDatePicker(
                    context: context,
                    initialDate: state.dataInvestimento ??
                        DateTime.now().subtract(const Duration(days: 7)),
                    firstDate: state.dataInicialSimulacao,
                    lastDate: state.dataFinalSimulacao,
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.dark(
                            primary: state.criptoSelecionada.cor,
                            onPrimary: Colors.white,
                            onSurface: Colors.white,
                          ),
                          textButtonTheme: TextButtonThemeData(
                            style: TextButton.styleFrom(
                              foregroundColor: state.criptoSelecionada.cor,
                            ),
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );

                  if (dataSelecionada != null) {
                    // Atualiza o estado usando context.read
                    final cryptoState = context.read<CryptoState>();
                    cryptoState.setDataInvestimento(dataSelecionada);
                    cryptoState.calcularSimulacao();
                  }
                },
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  state.dataInvestimento != null
                      ? '${state.dataInvestimento!.day.toString().padLeft(2, '0')}/${state.dataInvestimento!.month.toString().padLeft(2, '0')}/${state.dataInvestimento!.year}'
                      : 'Selecionar Data',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: state.criptoSelecionada.cor.withOpacity(0.2),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                        color: state.criptoSelecionada.cor.withOpacity(0.5)),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),
          // Resultados
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Preço Inicial (Compra):',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text(
                      state.precoInicial != null
                          ? _formatarPreco(
                              state.precoInicial!, state.moedaSelecionada)
                          : 'N/A',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 5),
                    const Text('Preço Final (Venda):',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text(
                      state.precoFinal != null
                          ? _formatarPreco(
                              state.precoFinal!, state.moedaSelecionada)
                          : 'N/A',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Ganho/Perda Simulado:',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text(
                      state.ganhoSimulado != null
                          ? _formatarPreco(
                              state.ganhoSimulado!, state.moedaSelecionada)
                          : 'N/A',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: state.ganhoSimulado != null
                            ? (state.ganhoSimulado! >= 0
                                ? Colors.greenAccent
                                : Colors.redAccent)
                            : Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET PRINCIPAL BUILD ---
  @override
  Widget build(BuildContext context) {
    // Usa context.watch<CryptoState>() para reagir às mudanças de estado
    final state = context.watch<CryptoState>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1a1a2e),
              Color(0xFF16213e),
              Color(0xFF0f3460),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Cabeçalho com seletores
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _mostrarSeletorCripto(context, state),
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color:
                                  state.criptoSelecionada.cor.withOpacity(0.5),
                              width: 2,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(state.criptoSelecionada.icone,
                                  color: state.criptoSelecionada.cor),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.criptoSelecionada.simbolo,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    state.criptoSelecionada.nome,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              const Icon(Icons.arrow_drop_down,
                                  color: Colors.white),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => _mostrarSeletorMoeda(context, state),
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: Colors.green.withOpacity(0.5),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              state.moedaSelecionada.codigo.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(Icons.arrow_drop_down,
                                color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Exibição de preço e Gráfico
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      // Exibição de preço
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: state.criptoSelecionada.cor
                                    .withOpacity(0.2),
                                boxShadow: [
                                  BoxShadow(
                                    color: state.criptoSelecionada.cor
                                        .withOpacity(0.3),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Icon(
                                state.criptoSelecionada.icone,
                                size: 80,
                                color: state.criptoSelecionada.cor,
                              ),
                            ),
                            const SizedBox(height: 30),
                            Text(
                              state.criptoSelecionada.nome.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white70,
                                letterSpacing: 4,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (state.carregando)
                              const CircularProgressIndicator(
                                color: Colors.orange,
                              )
                            else if (state.erro != null)
                              Column(
                                children: [
                                  const Icon(Icons.error_outline,
                                      color: Colors.red, size: 50),
                                  const SizedBox(height: 10),
                                  Text(
                                    state.erro!,
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                ],
                              )
                            else if (state.preco != null)
                              Column(
                                children: [
                                  Text(
                                    _formatarPreco(
                                        state.preco!, state.moedaSelecionada),
                                    style: TextStyle(
                                      fontSize: 56,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      shadows: [
                                        Shadow(
                                          color: state.criptoSelecionada.cor,
                                          blurRadius: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    state.moedaSelecionada.codigo.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.white.withOpacity(0.6),
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'Atualizado ${_tempoUltimaAtualizacao(state.ultimaAtualizacao)}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.4),
                                    ),
                                  ),
                                ],
                              )
                            else
                              const Text('Preço indisponível',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 24)),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Gráfico de Preços
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _buildChart(state),
                      ),

                      const SizedBox(height: 30),

                      // Simulador de Investimento
                      _buildSimulator(context, state),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Botão de atualizar
              Padding(
                padding: const EdgeInsets.all(20),
                child: ElevatedButton.icon(
                  onPressed: state.carregando || state.carregandoHistorico
                      ? null
                      : () {
                          // Usa context.read para chamar as funções de API
                          final cryptoState = context.read<CryptoState>();
                          cryptoState.buscarPreco();
                          cryptoState.buscarHistoricoDePrecos();
                        },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Atualizar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: state.criptoSelecionada.cor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

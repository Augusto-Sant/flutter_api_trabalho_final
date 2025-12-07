import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:aplicacao_cripto/models/criptomoeda.dart';
import 'package:aplicacao_cripto/models/dado_historico.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class TelaPrecoCripto extends StatefulWidget {
  const TelaPrecoCripto({Key? key}) : super(key: key);

  @override
  State<TelaPrecoCripto> createState() => _TelaPrecoCriptoState();
}

class _TelaPrecoCriptoState extends State<TelaPrecoCripto> {
  final List<Criptomoeda> criptos = [
    Criptomoeda(
      id: 'bitcoin',
      nome: 'Bitcoin',
      simbolo: 'BTC',
      icone: Icons.currency_bitcoin,
      cor: Colors.orange,
    ),
    Criptomoeda(
      id: 'ethereum',
      nome: 'Ethereum',
      simbolo: 'ETH',
      icone: Icons.diamond,
      cor: Colors.purple,
    ),
    Criptomoeda(
      id: 'tether',
      nome: 'Tether',
      simbolo: 'USDT',
      icone: Icons.attach_money,
      cor: Colors.green,
    ),
    Criptomoeda(
      id: 'binancecoin',
      nome: 'Binance Coin',
      simbolo: 'BNB',
      icone: Icons.account_balance,
      cor: Colors.yellow,
    ),
    Criptomoeda(
      id: 'solana',
      nome: 'Solana',
      simbolo: 'SOL',
      icone: Icons.wb_sunny,
      cor: Colors.cyan,
    ),
    Criptomoeda(
      id: 'ripple',
      nome: 'XRP',
      simbolo: 'XRP',
      icone: Icons.waves,
      cor: Colors.blue,
    ),
    Criptomoeda(
      id: 'cardano',
      nome: 'Cardano',
      simbolo: 'ADA',
      icone: Icons.hexagon,
      cor: Colors.indigo,
    ),
    Criptomoeda(
      id: 'dogecoin',
      nome: 'Dogecoin',
      simbolo: 'DOGE',
      icone: Icons.pets,
      cor: Colors.amber,
    ),
  ];

  final List<Moeda> moedas = [
    Moeda(codigo: 'usd', nome: 'Dólar Americano', simbolo: '\$'),
    Moeda(codigo: 'brl', nome: 'Real Brasileiro', simbolo: 'R\$'),
    Moeda(codigo: 'eur', nome: 'Euro', simbolo: '€'),
    Moeda(codigo: 'gbp', nome: 'Libra Esterlina', simbolo: '£'),
    Moeda(codigo: 'jpy', nome: 'Iene Japonês', simbolo: '¥'),
  ];
  // --------------------------------------------------------------------------------

  Criptomoeda criptoSelecionada = Criptomoeda(
    id: 'bitcoin',
    nome: 'Bitcoin',
    simbolo: 'BTC',
    icone: Icons.currency_bitcoin,
    cor: Colors.orange,
  );

  Moeda moedaSelecionada =
      Moeda(codigo: 'usd', nome: 'Dólar Americano', simbolo: '\$');

  double? preco;
  bool carregando = true;
  String? erro;
  Timer? _timer;
  DateTime? ultimaAtualizacao;

  // Novos estados para o histórico
  List<DadoHistorico> historicoPrecos = [];
  bool carregandoHistorico = true;
  DateTime dataInicialSimulacao =
      DateTime.now().subtract(const Duration(days: 30));
  DateTime dataFinalSimulacao = DateTime.now();

  // Estados para o simulador
  double valorInvestido = 100.0;
  DateTime? dataInvestimento = DateTime.now().subtract(const Duration(days: 7));
  double? precoInicial;
  double? precoFinal;
  double? ganhoSimulado;

  final TextEditingController _valorInvestidoController =
      TextEditingController(text: '100.00');

  @override
  void initState() {
    super.initState();
    buscarPreco();
    buscarHistoricoDePrecos(); // Busca inicial do histórico
    _timer = Timer.periodic(const Duration(seconds: 500), (timer) {
      buscarPreco();
      buscarHistoricoDePrecos(); // Atualiza o histórico periodicamente
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _valorInvestidoController.dispose();
    super.dispose();
  }

  // Função para buscar o preço atual (mantida do seu código)
  Future<void> buscarPreco() async {
    setState(() {
      carregando = true;
    });

    try {
      final url = Uri.parse('https://api.coingecko.com/api/v3/simple/price');
      final params = {
        'vs_currencies': moedaSelecionada.codigo,
        'ids': criptoSelecionada.id,
        'x_cg_demo_api_key': dotenv.env['COINGECKO_API_KEY'] ?? '',
      };

      final uri = url.replace(queryParameters: params);
      final resposta = await http.get(uri);

      if (resposta.statusCode == 200) {
        final dados = json.decode(resposta.body);
        setState(() {
          preco =
              dados[criptoSelecionada.id][moedaSelecionada.codigo].toDouble();
          carregando = false;
          erro = null;
          ultimaAtualizacao = DateTime.now();
        });
      } else {
        setState(() {
          erro = 'Falha ao carregar preço';
          carregando = false;
        });
      }
    } catch (e) {
      setState(() {
        erro = 'Erro: $e';
        carregando = false;
      });
    }
  }

  // FUNÇÃO PARA BUSCAR HISTÓRICO DE PREÇOS (Nova)
  Future<void> buscarHistoricoDePrecos() async {
    setState(() {
      carregandoHistorico = true;
      historicoPrecos = [];
      dataFinalSimulacao = DateTime.now();
      dataInicialSimulacao =
          dataFinalSimulacao.subtract(const Duration(days: 30));
    });

    try {
      // Converte DateTime para timestamp Unix em segundos
      final int timestampFrom =
          dataInicialSimulacao.millisecondsSinceEpoch ~/ 1000;
      final int timestampTo = dataFinalSimulacao.millisecondsSinceEpoch ~/ 1000;

      final url = Uri.parse(
          'https://api.coingecko.com/api/v3/coins/${criptoSelecionada.id}/market_chart/range');
      final params = {
        'vs_currency': moedaSelecionada.codigo,
        'from': timestampFrom.toString(),
        'to': timestampTo.toString(),
        'x_cg_demo_api_key': dotenv.env['COINGECKO_API_KEY'] ?? '',
      };

      final uri = url.replace(queryParameters: params);
      final resposta = await http.get(uri);

      if (resposta.statusCode == 200) {
        final dados = json.decode(resposta.body);
        final List<dynamic> prices = dados['prices'] ?? [];

        List<DadoHistorico> tempHistorico = prices.map((item) {
          return DadoHistorico(
            // O timestamp da API está em milissegundos
            data: DateTime.fromMillisecondsSinceEpoch(item[0]),
            preco: item[1].toDouble(),
          );
        }).toList();

        setState(() {
          historicoPrecos = tempHistorico;
          carregandoHistorico = false;
        });

        // Recalcula a simulação com os novos dados
        calcularSimulacao();
      } else {
        setState(() {
          carregandoHistorico = false;
        });
        // Lidar com erro da API de histórico, se necessário
      }
    } catch (e) {
      setState(() {
        carregandoHistorico = false;
      });
      // Lidar com erro de conexão, se necessário
    }
  }

  // FUNÇÃO PARA CALCULAR A SIMULAÇÃO (Nova)
  void calcularSimulacao() {
    if (historicoPrecos.isEmpty || dataInvestimento == null) {
      setState(() {
        precoInicial = null;
        precoFinal = null;
        ganhoSimulado = null;
      });
      return;
    }

    // Encontra o preço mais próximo da data de investimento
    DadoHistorico? precoNoInvestimento;

    // Encontra o preço mais próximo da data de investimento
    // A API retorna dados diários em "market_chart/range" quando a faixa é maior que 90 dias
    // No nosso caso (30 dias), ela retorna dados por hora.
    // Vamos apenas usar a data do último preço disponível como preço de venda (precoFinal)
    // E o preço mais próximo da data de investimento como preço de compra (precoInicial)

    final dataInvest = DateTime(
        dataInvestimento!.year, dataInvestimento!.month, dataInvestimento!.day);

    // Busca o preço na data de investimento (ignora o tempo, busca pelo dia)
    final DadoHistorico? precoCompra = historicoPrecos.reduce((a, b) {
      final diffA = (DateTime(a.data.year, a.data.month, a.data.day)
          .difference(dataInvest)
          .abs());
      final diffB = (DateTime(b.data.year, b.data.month, b.data.day)
          .difference(dataInvest)
          .abs());

      if (diffA.inDays == diffB.inDays) {
        // Se for o mesmo dia, pega o primeiro preço do dia
        return a.data.isBefore(b.data) ? a : b;
      }
      return diffA.inDays < diffB.inDays ? a : b;
    });

    // Pega o último preço disponível como preço final de venda
    final DadoHistorico precoVenda = historicoPrecos.last;

    if (precoCompra == null) {
      setState(() {
        precoInicial = null;
        precoFinal = null;
        ganhoSimulado = null;
      });
      return;
    }

    // Calcula o ganho
    final double quantidadeCripto = valorInvestido / precoCompra.preco;
    final double valorAtual = quantidadeCripto * precoVenda.preco;
    final double ganhoLiquido = valorAtual - valorInvestido;

    setState(() {
      precoInicial = precoCompra.preco;
      precoFinal = precoVenda.preco;
      ganhoSimulado = ganhoLiquido;
    });
  }

  // Funções de formatação (mantidas do seu código)
  String formatarPreco(double preco) {
    if (moedaSelecionada.codigo == 'jpy') {
      return '${moedaSelecionada.simbolo}${preco.toStringAsFixed(0)}';
    }
    return '${moedaSelecionada.simbolo}${preco.toStringAsFixed(2)}';
  }

  String tempoUltimaAtualizacao() {
    if (ultimaAtualizacao == null) return '';
    final agora = DateTime.now();
    final diferenca = agora.difference(ultimaAtualizacao!);

    if (diferenca.inSeconds < 60) {
      return 'há ${diferenca.inSeconds}s';
    } else {
      return 'há ${diferenca.inMinutes}m';
    }
  }

  // Funções para mostrar seletores de moeda/cripto (mantidas do seu código)
  void mostrarSeletorCripto() {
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
                  itemCount: criptos.length,
                  itemBuilder: (context, index) {
                    final cripto = criptos[index];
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
                      trailing: criptoSelecionada.id == cripto.id
                          ? const Icon(Icons.check, color: Colors.green)
                          : null,
                      onTap: () {
                        setState(() {
                          criptoSelecionada = cripto;
                          // Reseta a simulação
                          dataInvestimento = dataFinalSimulacao
                              .subtract(const Duration(days: 7));
                        });
                        Navigator.pop(context);
                        buscarPreco();
                        buscarHistoricoDePrecos(); // Busca o histórico para a nova cripto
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

  void mostrarSeletorMoeda() {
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
              ...moedas.map((moeda) {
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
                  trailing: moedaSelecionada.codigo == moeda.codigo
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
                  onTap: () {
                    setState(() {
                      moedaSelecionada = moeda;
                    });
                    Navigator.pop(context);
                    buscarPreco();
                    buscarHistoricoDePrecos(); // Busca o histórico para a nova moeda
                  },
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  // --- WIDGET DO GRÁFICO (Novo) ---
  Widget buildChart() {
    if (carregandoHistorico) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(color: Colors.white54),
      );
    }

    if (historicoPrecos.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: const Text('Dados históricos indisponíveis.',
            style: TextStyle(color: Colors.white54)),
      );
    }

    // Encontra o preço mínimo e máximo para definir os limites do eixo Y
    final double minPrice =
        historicoPrecos.map((e) => e.preco).reduce((a, b) => a < b ? a : b);
    final double maxPrice =
        historicoPrecos.map((e) => e.preco).reduce((a, b) => a > b ? a : b);
    final double priceRange = maxPrice - minPrice;
    final double bottomMargin = priceRange * 0.1;

    // Converte os dados do histórico para o formato LineChartBarData
    final List<FlSpot> spots = historicoPrecos.asMap().entries.map((entry) {
      // Usamos o índice (int) como valor X para o FlChart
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
                  // Mostra as datas de início, meio e fim
                  if (value.toInt() == 0 ||
                      value.toInt() == historicoPrecos.length ~/ 2 ||
                      value.toInt() == historicoPrecos.length - 1) {
                    final DateTime date = historicoPrecos[value.toInt()].data;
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
                  // Mostra os valores mínimo e máximo do eixo Y
                  if (value == minPrice || value == maxPrice) {
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text(
                        '${moedaSelecionada.simbolo}${value.toStringAsFixed(moedaSelecionada.codigo == 'jpy' ? 0 : 2)}',
                        style: TextStyle(
                          color: criptoSelecionada.cor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }
                  return Container();
                },
                interval: priceRange / 2, // Mostra 2 labels importantes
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
          maxX: (historicoPrecos.length - 1).toDouble(),
          minY: minPrice - bottomMargin,
          maxY: maxPrice + bottomMargin,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: criptoSelecionada.cor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    criptoSelecionada.cor.withOpacity(0.5),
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

  // --- WIDGET DO SIMULADOR (Novo) ---
  Widget buildSimulator() {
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
          // Seletor de Data
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _valorInvestidoController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Valor Investido (${moedaSelecionada.simbolo})',
                    labelStyle: TextStyle(color: Colors.white70),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white30),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: criptoSelecionada.cor),
                    ),
                  ),
                  onSubmitted: (value) {
                    final double? parsedValue = double.tryParse(value);
                    if (parsedValue != null && parsedValue > 0) {
                      setState(() {
                        valorInvestido = parsedValue;
                      });
                      calcularSimulacao();
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                onPressed: () async {
                  final DateTime? dataSelecionada = await showDatePicker(
                    context: context,
                    initialDate: dataInvestimento ??
                        DateTime.now().subtract(const Duration(days: 7)),
                    firstDate:
                        dataInicialSimulacao, // O primeiro dia que temos dados
                    lastDate:
                        dataFinalSimulacao, // O último dia que temos dados (hoje)
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.dark(
                            primary: criptoSelecionada.cor,
                            onPrimary: Colors.white,
                            onSurface: Colors.white,
                          ),
                          textButtonTheme: TextButtonThemeData(
                            style: TextButton.styleFrom(
                              foregroundColor: criptoSelecionada.cor,
                            ),
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );

                  if (dataSelecionada != null) {
                    setState(() {
                      dataInvestimento = dataSelecionada;
                    });
                    calcularSimulacao();
                  }
                },
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  dataInvestimento != null
                      ? '${dataInvestimento!.day.toString().padLeft(2, '0')}/${dataInvestimento!.month.toString().padLeft(2, '0')}/${dataInvestimento!.year}'
                      : 'Selecionar Data',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: criptoSelecionada.cor.withOpacity(0.2),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                        color: criptoSelecionada.cor.withOpacity(0.5)),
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
                      precoInicial != null
                          ? formatarPreco(precoInicial!)
                          : 'N/A',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 5),
                    const Text('Preço Final (Venda):',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text(
                      precoFinal != null ? formatarPreco(precoFinal!) : 'N/A',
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
                      ganhoSimulado != null
                          ? formatarPreco(ganhoSimulado!)
                          : 'N/A',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ganhoSimulado != null
                            ? (ganhoSimulado! >= 0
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

  @override
  Widget build(BuildContext context) {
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
              // Cabeçalho com seletores (mantido)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: mostrarSeletorCripto,
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: criptoSelecionada.cor.withOpacity(0.5),
                              width: 2,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(criptoSelecionada.icone,
                                  color: criptoSelecionada.cor),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    criptoSelecionada.simbolo,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    criptoSelecionada.nome,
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
                      onTap: mostrarSeletorMoeda,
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
                              moedaSelecionada.codigo.toUpperCase(),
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
                      // Exibição de preço (mantida)
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: criptoSelecionada.cor.withOpacity(0.2),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        criptoSelecionada.cor.withOpacity(0.3),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Icon(
                                criptoSelecionada.icone,
                                size: 80,
                                color: criptoSelecionada.cor,
                              ),
                            ),
                            const SizedBox(height: 30),
                            Text(
                              criptoSelecionada.nome.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white70,
                                letterSpacing: 4,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (carregando)
                              const CircularProgressIndicator(
                                color: Colors.orange,
                              )
                            else if (erro != null)
                              Column(
                                children: [
                                  const Icon(Icons.error_outline,
                                      color: Colors.red, size: 50),
                                  const SizedBox(height: 10),
                                  Text(
                                    erro!,
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                ],
                              )
                            else
                              Column(
                                children: [
                                  Text(
                                    formatarPreco(preco!),
                                    style: TextStyle(
                                      fontSize: 56,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      shadows: [
                                        Shadow(
                                          color: criptoSelecionada.cor,
                                          blurRadius: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    moedaSelecionada.codigo.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.white.withOpacity(0.6),
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'Atualizado ${tempoUltimaAtualizacao()}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.4),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Adiciona o Gráfico de Preços (Novo)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: buildChart(),
                      ),

                      const SizedBox(height: 30),

                      // Adiciona o Simulador de Investimento (Novo)
                      buildSimulator(),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Botão de atualizar (mantido)
              Padding(
                padding: const EdgeInsets.all(20),
                child: ElevatedButton.icon(
                  onPressed: carregando || carregandoHistorico
                      ? null
                      : () {
                          buscarPreco();
                          buscarHistoricoDePrecos();
                        },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Atualizar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: criptoSelecionada.cor,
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

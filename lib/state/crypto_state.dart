import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:aplicacao_cripto/models/criptomoeda.dart';
import 'package:aplicacao_cripto/models/dado_historico.dart';
import 'package:aplicacao_cripto/models/moeda.dart';

class CryptoState extends ChangeNotifier {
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

  Criptomoeda _criptoSelecionada = Criptomoeda(
    id: 'bitcoin',
    nome: 'Bitcoin',
    simbolo: 'BTC',
    icone: Icons.currency_bitcoin,
    cor: Colors.orange,
  );

  Moeda _moedaSelecionada =
      Moeda(codigo: 'usd', nome: 'Dólar Americano', simbolo: '\$');

  double? _preco;
  bool _carregando = true;
  String? _erro;
  Timer? _timer;
  DateTime? _ultimaAtualizacao;

  // Estados para o histórico
  List<DadoHistorico> _historicoPrecos = [];
  bool _carregandoHistorico = true;
  DateTime _dataFinalSimulacao = DateTime.now();
  DateTime _dataInicialSimulacao =
      DateTime.now().subtract(const Duration(days: 30));

  // Estados para o simulador
  double _valorInvestido = 100.0;
  DateTime? _dataInvestimento =
      DateTime.now().subtract(const Duration(days: 7));
  double? _precoInicial;
  double? _precoFinal;
  double? _ganhoSimulado;

  // --- Getters para acesso à UI (context.watch) ---
  Criptomoeda get criptoSelecionada => _criptoSelecionada;
  Moeda get moedaSelecionada => _moedaSelecionada;
  double? get preco => _preco;
  bool get carregando => _carregando;
  String? get erro => _erro;
  DateTime? get ultimaAtualizacao => _ultimaAtualizacao;
  List<DadoHistorico> get historicoPrecos => _historicoPrecos;
  bool get carregandoHistorico => _carregandoHistorico;
  DateTime get dataInicialSimulacao => _dataInicialSimulacao;
  DateTime get dataFinalSimulacao => _dataFinalSimulacao;
  double get valorInvestido => _valorInvestido;
  DateTime? get dataInvestimento => _dataInvestimento;
  double? get precoInicial => _precoInicial;
  double? get precoFinal => _precoFinal;
  double? get ganhoSimulado => _ganhoSimulado;

  // --- Construtor e Inicialização ---
  CryptoState({bool iniciarTimer = true}) {
    _dataFinalSimulacao = DateTime.now();
    _dataInicialSimulacao =
        _dataFinalSimulacao.subtract(const Duration(days: 30));

    buscarPreco();
    buscarHistoricoDePrecos();
    // Inicia o timer para atualização periódica (ajustado para 500 segundos, como no original)
    if (iniciarTimer) {
      _timer = Timer.periodic(const Duration(seconds: 500), (_) {
        buscarPreco();
        buscarHistoricoDePrecos();
      });
    }
  }

  // --- Dispose para limpar recursos ---
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // --- Setters para modificação (context.read) ---

  void setCriptoSelecionada(Criptomoeda novaCripto) {
    _criptoSelecionada = novaCripto;
    // Reseta a data de investimento para algo dentro do novo período de 30 dias
    _dataInvestimento = _dataFinalSimulacao.subtract(const Duration(days: 7));
    notifyListeners();
  }

  void setMoedaSelecionada(Moeda novaMoeda) {
    _moedaSelecionada = novaMoeda;
    notifyListeners();
  }

  void setValorInvestido(double novoValor) {
    _valorInvestido = novoValor;
    notifyListeners();
  }

  void setDataInvestimento(DateTime? novaData) {
    _dataInvestimento = novaData;
    notifyListeners();
  }

  Future<void> buscarPreco() async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      final url = Uri.parse('https://api.coingecko.com/api/v3/simple/price');
      final params = {
        'vs_currencies': _moedaSelecionada.codigo,
        'ids': _criptoSelecionada.id,
        'x_cg_demo_api_key': dotenv.env['COINGECKO_API_KEY'] ?? '',
      };

      final uri = url.replace(queryParameters: params);
      final resposta = await http.get(uri);

      if (resposta.statusCode == 200) {
        final dados = json.decode(resposta.body);
        _preco =
            dados[_criptoSelecionada.id][_moedaSelecionada.codigo].toDouble();
        _carregando = false;
        _ultimaAtualizacao = DateTime.now();
      } else {
        _erro = 'Falha ao carregar preço';
        _carregando = false;
      }
    } catch (e) {
      _erro = 'Erro: $e';
      _carregando = false;
    } finally {
      notifyListeners();
    }
  }

  Future<void> buscarHistoricoDePrecos() async {
    _carregandoHistorico = true;
    _historicoPrecos = [];
    _dataFinalSimulacao = DateTime.now();
    _dataInicialSimulacao =
        _dataFinalSimulacao.subtract(const Duration(days: 30));
    notifyListeners();

    try {
      final int timestampFrom =
          _dataInicialSimulacao.millisecondsSinceEpoch ~/ 1000;
      final int timestampTo =
          _dataFinalSimulacao.millisecondsSinceEpoch ~/ 1000;

      final url = Uri.parse(
          'https://api.coingecko.com/api/v3/coins/${_criptoSelecionada.id}/market_chart/range');
      final params = {
        'vs_currency': _moedaSelecionada.codigo,
        'from': timestampFrom.toString(),
        'to': timestampTo.toString(),
        'x_cg_demo_api_key': dotenv.env['COINGECKO_API_KEY'] ?? '',
      };

      final uri = url.replace(queryParameters: params);
      final resposta = await http.get(uri);

      if (resposta.statusCode == 200) {
        final dados = json.decode(resposta.body);
        final List<dynamic> prices = dados['prices'] ?? [];

        _historicoPrecos = prices.map((item) {
          return DadoHistorico(
            data: DateTime.fromMillisecondsSinceEpoch(item[0]),
            preco: item[1].toDouble(),
          );
        }).toList();

        _carregandoHistorico = false;

        // Recalcula a simulação com os novos dados
        calcularSimulacao();
      } else {
        _carregandoHistorico = false;
      }
    } catch (e) {
      _carregandoHistorico = false;
    } finally {
      notifyListeners();
    }
  }

  void calcularSimulacao() {
    if (_historicoPrecos.isEmpty || _dataInvestimento == null) {
      _precoInicial = null;
      _precoFinal = null;
      _ganhoSimulado = null;
      notifyListeners();
      return;
    }

    final dataInvest = DateTime(_dataInvestimento!.year,
        _dataInvestimento!.month, _dataInvestimento!.day);

    // Busca o preço mais próximo da data de investimento
    final DadoHistorico? precoCompra = _historicoPrecos.reduce((a, b) {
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
    final DadoHistorico precoVenda = _historicoPrecos.last;

    if (precoCompra == null) {
      _precoInicial = null;
      _precoFinal = null;
      _ganhoSimulado = null;
      notifyListeners();
      return;
    }

    // Calcula o ganho
    final double quantidadeCripto = _valorInvestido / precoCompra.preco;
    final double valorAtual = quantidadeCripto * precoVenda.preco;
    final double ganhoLiquido = valorAtual - _valorInvestido;

    _precoInicial = precoCompra.preco;
    _precoFinal = precoVenda.preco;
    _ganhoSimulado = ganhoLiquido;

    notifyListeners();
  }
}

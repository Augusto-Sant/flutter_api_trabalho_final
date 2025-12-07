# Aplicação Cripto

Aplicativo Flutter para rastreamento de preços de criptomoedas em tempo real com histórico de preços e simulador de investimentos.

## Requisitos

Flutter SDK 3.0.0 ou superior e conexão com internet.

## Instalação

Clone o repositório e instale as dependências:

```bash
git clone <url-do-repositorio>
cd aplicacao_cripto
flutter pub get
```

Crie um arquivo `.env` na raiz do projeto com sua chave da API CoinGecko (plataforma que fornece dados de preços de criptomoedas):
https://www.coingecko.com/en/api/pricing, A chave é gratuita na versão DEMO, onde eles disponibilizam uma API-KEY gratuita.


```
COINGECKO_API_KEY=sua_chave_aqui
```

Execute o aplicativo:

```bash
flutter run
```

## Estrutura

```
lib/
├── main.dart
├── models/
│   ├── criptomoeda.dart
│   └── dado_historico.dart
└── screens/
    ├── splash_screen.dart
    └── tela_preco_cripto.dart
```

## Testes

Execute todos os testes:

```bash
flutter test
```
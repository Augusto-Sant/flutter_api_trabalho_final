import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  test('CoinGecko API está respondendo', () async {
    final uri = Uri.parse(
      'https://api.coingecko.com/api/v3/simple/price?ids=bitcoin&vs_currencies=usd',
    );

    final res = await http.get(uri);

    expect(res.statusCode, 200);

    final jsonData = json.decode(res.body);

    expect(jsonData['bitcoin']['usd'], isNotNull);
  });
}

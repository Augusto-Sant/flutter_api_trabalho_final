import 'package:flutter/material.dart';

class Criptomoeda {
  final String id;
  final String nome;
  final String simbolo;
  final IconData icone;
  final Color cor;

  Criptomoeda({
    required this.id,
    required this.nome,
    required this.simbolo,
    required this.icone,
    required this.cor,
  });
}

class Moeda {
  final String codigo;
  final String nome;
  final String simbolo;

  Moeda({
    required this.codigo,
    required this.nome,
    required this.simbolo,
  });
}

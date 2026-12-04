import 'package:flutter/material.dart';

class Cores {
  static const primaria = Color(0xFF0B7EA3);
  static const primariaEscura = Color(0xFF08627F);
  static const primariaClara = Color(0xFFE3F2F8);
  static const azulNoite = Color(0xFF0B2545);
  static const fundo = Color(0xFFF3F7FA);
  static const cartao = Colors.white;
  static const borda = Color(0xFFDCE6EE);
  static const texto = Color(0xFF14212B);
  static const textoSuave = Color(0xFF5A6B78);
  static const verde = Color(0xFF1F8A4C);
  static const verdeClaro = Color(0xFFE3F5EA);
  static const amarelo = Color(0xFFA76200);
  static const amareloClaro = Color(0xFFFFF3DC);
  static const vermelho = Color(0xFFC0392B);
  static const vermelhoClaro = Color(0xFFFDE8E6);
}

class Medidas {
  static const raio = 14.0;
  static const espaco = 16.0;
  static const alturaBotao = 54.0;
}

class Breakpoints {
  static const compacto = 600.0;
  static const expandido = 900.0;

  static double larguraConteudo(double larguraTela) {
    if (larguraTela >= expandido) return 760;
    if (larguraTela >= compacto) return 600;
    return larguraTela;
  }
}

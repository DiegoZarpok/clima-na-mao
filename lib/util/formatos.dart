import 'package:flutter/services.dart';

String dois(int n) => n.toString().padLeft(2, '0');

String milhar(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

String dinheiro(double valor) {
  final negativo = valor < 0;
  final centavos = (valor.abs() * 100).round();
  final inteiro = centavos ~/ 100;
  final decimal = centavos % 100;
  return '${negativo ? '-' : ''}R\$ ${milhar(inteiro)},${dois(decimal)}';
}

String dinheiroCurto(double valor) => dinheiro(valor).replaceAll(',00', '');

String dataBR(DateTime d) => '${dois(d.day)}/${dois(d.month)}/${d.year}';

String mesAno(DateTime d) => '${dois(d.month)}/${d.year.toString().substring(2)}';

const _diasSemana = ['segunda-feira', 'terça-feira', 'quarta-feira', 'quinta-feira', 'sexta-feira', 'sábado', 'domingo'];
const _meses = ['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'];

String dataExtenso(DateTime d) {
  final texto = '${_diasSemana[d.weekday - 1]}, ${d.day} de ${_meses[d.month - 1]}';
  return texto[0].toUpperCase() + texto.substring(1);
}

String soNumeros(String texto) => texto.replaceAll(RegExp(r'\D'), '');

String telefoneBR(String telefone) {
  final n = soNumeros(telefone);
  if (n.length == 11) return '(${n.substring(0, 2)}) ${n.substring(2, 7)}-${n.substring(7)}';
  if (n.length == 10) return '(${n.substring(0, 2)}) ${n.substring(2, 6)}-${n.substring(6)}';
  return telefone;
}

String iniciais(String nome) {
  final partes = nome.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).take(2);
  return partes.map((p) => p[0].toUpperCase()).join();
}

double lerValor(String texto) {
  var s = texto.trim();
  if (s.contains(',')) s = s.replaceAll('.', '').replaceAll(',', '.');
  return double.tryParse(s) ?? 0;
}

String valorParaCampo(double valor) {
  if (valor == valor.roundToDouble()) return valor.toStringAsFixed(0);
  return valor.toStringAsFixed(2).replaceAll('.', ',');
}

class MascaraTelefone extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var n = soNumeros(newValue.text);
    if (n.length > 11) n = n.substring(0, 11);
    String texto;
    if (n.length > 6) {
      texto = '(${n.substring(0, 2)}) ${n.substring(2, n.length - 4)}-${n.substring(n.length - 4)}';
    } else if (n.length > 2) {
      texto = '(${n.substring(0, 2)}) ${n.substring(2)}';
    } else {
      texto = n;
    }
    return TextEditingValue(text: texto, selection: TextSelection.collapsed(offset: texto.length));
  }
}

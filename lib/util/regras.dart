import 'formatos.dart';

const horaAbre = 7;
const horaFecha = 19;
const horaFechaSabado = 12;

const tiposServico = ['Instalação', 'Manutenção', 'Limpeza', 'Reparo'];

const maoDeObraSugerida = <String, double>{
  'Instalação': 450,
  'Manutenção': 250,
  'Limpeza': 180,
  'Reparo': 200,
};

const problemasComuns = ['Não gela', 'Vazamento de água', 'Barulho', 'Não liga', 'Mau cheiro', 'Preventiva', 'Instalação nova'];

const checklists = <String, List<String>>{
  'Instalação': ['Conferir local e voltagem', 'Fixar suporte e evaporadora', 'Passar tubulação e dreno', 'Vácuo na tubulação', 'Teste de funcionamento'],
  'Manutenção': ['Medir pressão do gás', 'Limpar filtros', 'Verificar dreno', 'Conferir parte elétrica', 'Teste de temperatura'],
  'Limpeza': ['Proteger o ambiente', 'Limpar filtros', 'Higienizar serpentina', 'Limpar bandeja e dreno', 'Teste de funcionamento'],
  'Reparo': ['Diagnóstico do defeito', 'Troca da peça', 'Conferir parte elétrica', 'Teste de funcionamento'],
};

const formasPagamento = ['Pix', 'Dinheiro', 'Cartão de crédito', 'Cartão de débito'];

DateTime soData(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime hoje() => soData(DateTime.now());

int? horaDeFechar(DateTime data) {
  if (data.weekday == DateTime.sunday) return null;
  if (data.weekday == DateTime.saturday) return horaFechaSabado;
  return horaFecha;
}

List<String> horariosDisponiveis(DateTime data, {DateTime? agora}) {
  final fecha = horaDeFechar(data);
  if (fecha == null) return [];
  final lista = <String>[];
  for (var h = horaAbre; h <= fecha; h++) {
    lista.add('${dois(h)}:00');
    if (h < fecha) lista.add('${dois(h)}:30');
  }
  final referencia = agora ?? DateTime.now();
  if (soData(data) != soData(referencia)) return lista;
  final minutosAgora = referencia.hour * 60 + referencia.minute;
  return lista.where((hora) {
    final p = hora.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]) > minutosAgora;
  }).toList();
}

bool agendamentoValido(DateTime? data, String? hora, {DateTime? agora}) {
  if (data == null || hora == null) return false;
  final referencia = agora ?? DateTime.now();
  if (soData(data).isBefore(soData(referencia))) return false;
  return horariosDisponiveis(data, agora: referencia).contains(hora);
}

DateTime proximoDiaComHorario({DateTime? agora}) {
  final referencia = agora ?? DateTime.now();
  for (var i = 0; i < 8; i++) {
    final dia = soData(referencia).add(Duration(days: i));
    if (horariosDisponiveis(dia, agora: referencia).isNotEmpty) return dia;
  }
  return soData(referencia).add(const Duration(days: 1));
}

int maxParcelas(double valor) {
  if (valor > 800) return 10;
  if (valor <= 500) return 6;
  return 5;
}

String textoParcelas(double valor, int parcelas) {
  if (parcelas <= 1) return 'à vista';
  return '${parcelas}x de ${dinheiro(valor / parcelas)} sem juros';
}

bool emailValido(String email) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(email.trim());

bool senhaValida(String senha) => senha.length >= 6 && RegExp(r'[0-9]').hasMatch(senha);

int forcaSenha(String senha) {
  var pontos = 0;
  if (senha.length >= 6) pontos++;
  if (senha.length >= 10) pontos++;
  if (RegExp(r'[0-9]').hasMatch(senha) && RegExp(r'[a-zA-Z]').hasMatch(senha)) pontos++;
  if (RegExp(r'[A-Z]').hasMatch(senha) && RegExp(r'[a-z]').hasMatch(senha)) pontos++;
  if (RegExp(r'[^a-zA-Z0-9]').hasMatch(senha)) pontos++;
  if (pontos <= 1) return 1;
  if (pontos <= 3) return 2;
  return 3;
}

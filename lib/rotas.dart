import 'package:flutter/material.dart';

import 'estado/app_estado.dart';
import 'modelos/modelos.dart';
import 'telas/cliente.dart';
import 'telas/criar_conta.dart';
import 'telas/entrar.dart';
import 'telas/equipamento.dart';
import 'telas/execucao.dart';
import 'telas/nova_os.dart';
import 'telas/os_detalhe.dart';
import 'telas/pagamento.dart';
import 'telas/principal.dart';
import 'telas/recibo.dart';

class Rotas {
  static const entrar = '/';
  static const criarConta = '/criar-conta';
  static const contaCriada = '/conta-criada';
  static const principal = '/principal';
  static const cliente = '/cliente';
  static const equipamento = '/equipamento';
  static const novaOS = '/nova-os';
  static const os = '/os';
  static const execucao = '/execucao';
  static const pagamento = '/pagamento';
  static const recibo = '/recibo';

  static const _publicas = {entrar, criarConta, contaCriada};

  static Route<dynamic> gerar(RouteSettings config) {
    final arg = config.arguments;
    Widget tela;
    switch (config.name) {
      case entrar:
        tela = TelaEntrar(emailInicial: arg is String ? arg : null);
        break;
      case criarConta:
        tela = const TelaCriarConta();
        break;
      case contaCriada:
        tela = arg is Usuario ? TelaContaCriada(usuario: arg) : const TelaEntrar();
        break;
      case principal:
        tela = const TelaPrincipal();
        break;
      case cliente:
        tela = arg is String ? TelaCliente(clienteId: arg) : const TelaNaoEncontrada();
        break;
      case equipamento:
        tela = arg is String ? TelaEquipamento(equipamentoId: arg) : const TelaNaoEncontrada();
        break;
      case novaOS:
        tela = TelaNovaOS(equipamentoId: arg is String ? arg : null);
        break;
      case os:
        tela = arg is int ? TelaOS(osId: arg) : const TelaNaoEncontrada();
        break;
      case execucao:
        tela = arg is int ? TelaExecucao(osId: arg) : const TelaNaoEncontrada();
        break;
      case pagamento:
        tela = arg is int ? TelaPagamento(osId: arg) : const TelaNaoEncontrada();
        break;
      case recibo:
        tela = arg is int ? TelaRecibo(osId: arg) : const TelaNaoEncontrada();
        break;
      default:
        tela = const TelaNaoEncontrada();
    }
    final publica = _publicas.contains(config.name);
    return MaterialPageRoute<dynamic>(settings: config, builder: (_) => publica ? tela : Protegida(child: tela));
  }
}

class Protegida extends StatelessWidget {
  const Protegida({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return EstadoProvider.of(context).logado ? child : const TelaEntrar();
  }
}

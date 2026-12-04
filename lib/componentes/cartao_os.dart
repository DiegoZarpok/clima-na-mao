import 'package:flutter/material.dart';

import '../estado/app_estado.dart';
import '../modelos/modelos.dart';
import '../rotas.dart';
import '../util/formatos.dart';
import '../util/regras.dart';
import 'componentes.dart';

String quandoOS(OrdemServico os) {
  final hora = os.hora == null ? '' : ' ${os.hora}';
  if (soData(os.data) == hoje()) return 'Hoje$hora';
  return '${dataBR(os.data)}$hora';
}

class CartaoOS extends StatelessWidget {
  const CartaoOS(this.os, {super.key});
  final OrdemServico os;

  @override
  Widget build(BuildContext context) {
    final estado = EstadoProvider.of(context);
    final cliente = estado.cliente(os.clienteId);
    final equipamento = estado.equipamento(os.equipamentoId);
    return ItemLista(
      key: Key('os-${os.id}'),
      titulo: cliente.nome,
      linhas: ['${os.tipo} · ${equipamento.nome}', 'OS #${os.id} · ${quandoOS(os)}'],
      fim: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          EtiquetaStatus(os.status),
          const SizedBox(height: 6),
          Text(dinheiro(os.total), style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
      onTap: () => Navigator.pushNamed(context, Rotas.os, arguments: os.id),
    );
  }
}

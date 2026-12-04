import 'package:flutter/material.dart';

import '../componentes/acoes.dart';
import '../componentes/cadastros.dart';
import '../componentes/cartao_os.dart';
import '../componentes/componentes.dart';
import '../estado/app_estado.dart';
import '../rotas.dart';
import '../tema/cores.dart';

class TelaCliente extends StatelessWidget {
  const TelaCliente({super.key, required this.clienteId});
  final String clienteId;

  @override
  Widget build(BuildContext context) {
    final estado = EstadoProvider.of(context);
    final cliente = estado.cliente(clienteId);
    final equipamentos = estado.equipamentosDo(clienteId);
    final ordens = estado.ordensDoCliente(clienteId);
    return Scaffold(
      appBar: barraTopo(cliente.nome, subtitulo: 'Cliente'),
      body: Conteudo(
        children: [
          CartaoContato(
            cliente: cliente,
            aoLigar: () => ligar(context, cliente.telefone),
            aoWhatsapp: () => whatsapp(context, cliente.telefone),
          ),
          const TituloSecao('Equipamentos'),
          if (equipamentos.isEmpty) const EstadoVazio('Nenhum equipamento ainda.', icone: Icons.ac_unit),
          for (final e in equipamentos)
            ItemLista(
              key: Key('equip-${e.id}'),
              titulo: e.nome,
              linhas: ['${e.ambiente} · ${estado.ordensDoEquipamento(e.id).length} serviço(s)'],
              inicio: const Avatar(icone: Icons.ac_unit),
              fim: const Icon(Icons.chevron_right, color: Cores.textoSuave),
              onTap: () => Navigator.pushNamed(context, Rotas.equipamento, arguments: e.id),
            ),
          BotaoSecundario('Adicionar equipamento', icone: Icons.add, onPressed: () async {
            final novo = await folhaNovoEquipamento(context, clienteId);
            if (novo != null && context.mounted) avisar(context, 'Equipamento cadastrado');
          }),
          const TituloSecao('Serviços'),
          if (ordens.isEmpty) const EstadoVazio('Nenhum serviço registrado.'),
          for (final os in ordens) CartaoOS(os),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../componentes/componentes.dart';
import '../estado/app_estado.dart';
import '../modelos/modelos.dart';
import '../rotas.dart';
import '../tema/cores.dart';
import '../util/formatos.dart';

class TelaEquipamento extends StatelessWidget {
  const TelaEquipamento({super.key, required this.equipamentoId});
  final String equipamentoId;

  @override
  Widget build(BuildContext context) {
    final estado = EstadoProvider.of(context);
    final e = estado.equipamento(equipamentoId);
    final cliente = estado.cliente(e.clienteId);
    final ordens = estado.ordensDoEquipamento(equipamentoId);
    final total = ordens.where((o) => o.status == StatusOS.paga).fold<double>(0, (s, o) => s + o.total);
    return Scaffold(
      appBar: barraTopo(e.nome, subtitulo: cliente.nome),
      body: Conteudo(
        rodape: true,
        children: [
          Row(
            children: [
              Indicador(valor: '${ordens.length}', rotulo: 'serviços'),
              const SizedBox(width: 8),
              Indicador(valor: ordens.isEmpty ? '-' : mesAno(ordens.first.data), rotulo: 'último'),
              const SizedBox(width: 8),
              Indicador(valor: dinheiroCurto(total), rotulo: 'total'),
            ],
          ),
          const Espaco(12),
          Cartao(child: Text('Ambiente: ${e.ambiente}   ·   Gás: ${e.gas}', style: const TextStyle(fontSize: 14.5))),
          const TituloSecao('Linha do tempo'),
          if (ordens.isEmpty) const EstadoVazio('Este equipamento ainda não tem serviços.', icone: Icons.history),
          for (final os in ordens)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      const SizedBox(height: 18),
                      Container(width: 12, height: 12, decoration: const BoxDecoration(color: Cores.primaria, shape: BoxShape.circle)),
                    ],
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Cartao(
                      onTap: () => Navigator.pushNamed(context, Rotas.os, arguments: os.id),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(os.tipo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16.5))),
                              EtiquetaStatus(os.status),
                            ],
                          ),
                          const Espaco(4),
                          Text(
                            [
                              dataBR(os.data),
                              os.materiais.isEmpty ? os.descricao : os.materiais.map((m) => m.nome.replaceAll(RegExp(r' \(.*\)'), '')).join(', '),
                              if (os.fotos.isNotEmpty) '${os.fotos.length} foto(s)',
                            ].where((t) => t.isNotEmpty).join(' · '),
                            style: const TextStyle(color: Cores.textoSuave, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: BarraAcao(children: [
        BotaoPrincipal(
          'Abrir nova OS neste equipamento',
          key: const Key('nova-os-equipamento'),
          onPressed: () => Navigator.pushNamed(context, Rotas.novaOS, arguments: equipamentoId),
        ),
      ]),
    );
  }
}

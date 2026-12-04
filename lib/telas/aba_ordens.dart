import 'package:flutter/material.dart';

import '../componentes/cartao_os.dart';
import '../componentes/componentes.dart';
import '../estado/app_estado.dart';
import '../modelos/modelos.dart';

class AbaOrdens extends StatelessWidget {
  const AbaOrdens({super.key, required this.filtro, required this.aoMudarFiltro});
  final StatusOS? filtro;
  final ValueChanged<StatusOS?> aoMudarFiltro;

  @override
  Widget build(BuildContext context) {
    final estado = EstadoProvider.of(context);
    final lista = estado.ordens.where((o) => filtro == null || o.status == filtro).toList()
      ..sort((a, b) {
        final c = b.data.compareTo(a.data);
        return c != 0 ? c : (b.hora ?? '').compareTo(a.hora ?? '');
      });
    const opcoes = ['todas', 'aberta', 'execucao', 'receber', 'paga'];
    const rotulos = {'todas': 'Todas', 'aberta': 'Abertas', 'execucao': 'Em execução', 'receber': 'A receber', 'paga': 'Pagas'};
    final atual = filtro == null ? 'todas' : filtro!.name;
    return Scaffold(
      appBar: barraTopo('Ordens de serviço', subtitulo: '${lista.length} ordem(ns)', voltar: false),
      body: Conteudo(
        children: [
          Escolhas(
            opcoes: opcoes,
            selecionadas: {atual},
            rotulos: rotulos,
            onTap: (v) => aoMudarFiltro(v == 'todas' ? null : StatusOS.values.byName(v)),
          ),
          const Espaco(14),
          if (lista.isEmpty) const EstadoVazio('Nenhuma ordem com este status.'),
          for (final os in lista) CartaoOS(os),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../componentes/cadastros.dart';
import '../componentes/componentes.dart';
import '../estado/app_estado.dart';
import '../rotas.dart';
import '../tema/cores.dart';
import '../util/formatos.dart';
import '../util/regras.dart';

class AbaCaixa extends StatefulWidget {
  const AbaCaixa({super.key});

  @override
  State<AbaCaixa> createState() => _AbaCaixaState();
}

class _AbaCaixaState extends State<AbaCaixa> {
  String _periodo = 'mes';

  DateTime _inicio() {
    final h = hoje();
    switch (_periodo) {
      case 'hoje':
        return h;
      case 'semana':
        return h.subtract(const Duration(days: 6));
      case 'mes':
        return DateTime(h.year, h.month, 1);
      default:
        return DateTime(2000);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoProvider.of(context);
    final inicio = _inicio();
    final h = hoje();
    final lancamentos = estado.caixa.where((l) => !soData(l.data).isBefore(inicio) && !soData(l.data).isAfter(h)).toList()
      ..sort((a, b) => b.data.compareTo(a.data));
    final entradas = lancamentos.where((l) => l.entrada).fold<double>(0, (s, l) => s + l.valor);
    final saidas = lancamentos.where((l) => !l.entrada).fold<double>(0, (s, l) => s + l.valor);
    const rotulos = {'hoje': 'Hoje', 'semana': '7 dias', 'mes': 'Este mês', 'tudo': 'Tudo'};
    return Scaffold(
      appBar: barraTopo('Caixa', subtitulo: 'Entradas e saídas', voltar: false),
      body: Conteudo(
        children: [
          Escolhas(opcoes: rotulos.keys.toList(), selecionadas: {_periodo}, rotulos: rotulos, onTap: (v) => setState(() => _periodo = v)),
          const Espaco(14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Cores.azulNoite, borderRadius: BorderRadius.circular(Medidas.raio)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Saldo · ${rotulos[_periodo]}', style: const TextStyle(color: Colors.white70)),
                Text(dinheiro(entradas - saidas),
                    key: const Key('saldo'), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
                const Espaco(10),
                Row(
                  children: [
                    Expanded(child: _parte('Entradas', entradas, const Color(0xFF7BE0A5))),
                    Expanded(child: _parte('Saídas', saidas, const Color(0xFFFFB4A8))),
                  ],
                ),
              ],
            ),
          ),
          const Espaco(14),
          BotaoSecundario('Registrar saída', icone: Icons.add, onPressed: () => folhaNovaSaida(context)),
          const TituloSecao('Lançamentos'),
          if (lancamentos.isEmpty) const EstadoVazio('Nenhum lançamento neste período.'),
          for (final l in lancamentos)
            ItemLista(
              titulo: l.descricao,
              linhas: ['${dataBR(l.data)} · ${l.forma}'],
              fim: Text(
                '${l.entrada ? '+' : '-'} ${dinheiro(l.valor)}',
                style: TextStyle(fontWeight: FontWeight.w700, color: l.entrada ? Cores.verde : Cores.vermelho),
              ),
              onTap: l.osId == null ? null : () => Navigator.pushNamed(context, Rotas.os, arguments: l.osId),
            ),
        ],
      ),
    );
  }

  Widget _parte(String rotulo, double valor, Color cor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(rotulo, style: const TextStyle(color: Colors.white70, fontSize: 14)),
        Text(dinheiro(valor), style: TextStyle(color: cor, fontSize: 17, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

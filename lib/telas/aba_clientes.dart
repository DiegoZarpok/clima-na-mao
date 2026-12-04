import 'package:flutter/material.dart';

import '../componentes/cadastros.dart';
import '../componentes/componentes.dart';
import '../estado/app_estado.dart';
import '../rotas.dart';
import '../tema/cores.dart';
import '../util/formatos.dart';

class AbaClientes extends StatefulWidget {
  const AbaClientes({super.key});

  @override
  State<AbaClientes> createState() => _AbaClientesState();
}

class _AbaClientesState extends State<AbaClientes> {
  final _busca = TextEditingController();

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoProvider.of(context);
    final termo = _busca.text.trim().toLowerCase();
    final numeros = soNumeros(termo);
    final achados = estado.clientes
        .where((c) => c.nome.toLowerCase().contains(termo) || (numeros.isNotEmpty && c.telefone.contains(numeros)))
        .toList();
    return Scaffold(
      appBar: barraTopo('Clientes', subtitulo: '${estado.clientes.length} cadastrados', voltar: false),
      body: Conteudo(
        children: [
          TextField(
            key: const Key('busca-clientes'),
            controller: _busca,
            onChanged: (_) => setState(() {}),
            decoration: decoracaoCampo('Buscar', dica: 'Nome ou telefone', sufixo: const Icon(Icons.search)),
          ),
          const Espaco(12),
          if (achados.isEmpty) EstadoVazio('Nenhum cliente encontrado para "${_busca.text}".', icone: Icons.person_search),
          for (final c in achados)
            ItemLista(
              key: Key('cliente-${c.id}'),
              titulo: c.nome,
              linhas: ['${telefoneBR(c.telefone)} · ${estado.equipamentosDo(c.id).length} equipamento(s)'],
              inicio: Avatar(texto: iniciais(c.nome)),
              fim: const Icon(Icons.chevron_right, color: Cores.textoSuave),
              onTap: () => Navigator.pushNamed(context, Rotas.cliente, arguments: c.id),
            ),
          const Espaco(4),
          BotaoSecundario('Cadastrar cliente', icone: Icons.person_add_alt, onPressed: () async {
            final novo = await folhaNovoCliente(context);
            if (novo != null && context.mounted) {
              avisar(context, 'Cliente ${novo.nome} cadastrado');
              Navigator.pushNamed(context, Rotas.cliente, arguments: novo.id);
            }
          }),
        ],
      ),
    );
  }
}

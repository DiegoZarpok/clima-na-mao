import 'package:flutter/material.dart';

import '../estado/app_estado.dart';
import '../modelos/modelos.dart';
import '../tema/cores.dart';
import '../util/formatos.dart';
import 'componentes.dart';

Future<Cliente?> folhaNovoCliente(BuildContext context) {
  final estado = EstadoProvider.ler(context);
  final nome = TextEditingController();
  final telefone = TextEditingController();
  final endereco = TextEditingController();
  String? erroNome;
  String? erroTelefone;
  return abrirFolha<Cliente>(context, (ctx) {
    return StatefulBuilder(builder: (ctx, setFolha) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Novo cliente', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
          const Espaco(14),
          TextField(key: const Key('cliente-nome'), controller: nome, decoration: decoracaoCampo('Nome *', dica: 'Ex.: Maria Souza', erro: erroNome)),
          const Espaco(12),
          TextField(
            key: const Key('cliente-telefone'),
            controller: telefone,
            keyboardType: TextInputType.phone,
            inputFormatters: [MascaraTelefone()],
            decoration: decoracaoCampo('Telefone / WhatsApp *', dica: '(73) 99999-9999', erro: erroTelefone),
          ),
          const Espaco(12),
          TextField(controller: endereco, decoration: decoracaoCampo('Endereço', dica: 'Rua, número - bairro')),
          const Espaco(16),
          BotaoPrincipal('Salvar', onPressed: () {
            final numero = soNumeros(telefone.text);
            setFolha(() {
              erroNome = nome.text.trim().isEmpty ? 'Informe o nome do cliente.' : null;
              erroTelefone = numero.length < 10 ? 'Telefone com DDD (10 ou 11 números).' : null;
            });
            if (erroNome != null || erroTelefone != null) return;
            final c = estado.adicionarCliente(nome: nome.text, telefone: numero, endereco: endereco.text);
            Navigator.pop(ctx, c);
          }),
        ],
      );
    });
  });
}

Future<Equipamento?> folhaNovoEquipamento(BuildContext context, String clienteId) {
  final estado = EstadoProvider.ler(context);
  final marca = TextEditingController();
  final ambiente = TextEditingController();
  var tipo = 'Split';
  var btu = '12000';
  var gas = 'R410A';
  String? erroMarca;
  const btus = ['7500', '9000', '12000', '18000', '24000', '36000'];
  return abrirFolha<Equipamento>(context, (ctx) {
    return StatefulBuilder(builder: (ctx, setFolha) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Novo equipamento', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
          const Espaco(14),
          const Rotulo('Tipo'),
          Escolhas(opcoes: const ['Split', 'Janela', 'Piso-teto', 'Cassete'], selecionadas: {tipo}, onTap: (v) => setFolha(() => tipo = v)),
          const Espaco(14),
          TextField(key: const Key('equip-marca'), controller: marca, decoration: decoracaoCampo('Marca *', dica: 'Ex.: Samsung', erro: erroMarca)),
          const Espaco(14),
          const Rotulo('Capacidade (BTU)'),
          Escolhas(
            opcoes: btus,
            selecionadas: {btu},
            rotulos: {for (final b in btus) b: milhar(int.parse(b))},
            onTap: (v) => setFolha(() => btu = v),
          ),
          const Espaco(14),
          TextField(controller: ambiente, decoration: decoracaoCampo('Ambiente', dica: 'Ex.: Sala')),
          const Espaco(14),
          const Rotulo('Gás'),
          Escolhas(opcoes: const ['R410A', 'R32', 'R22'], selecionadas: {gas}, onTap: (v) => setFolha(() => gas = v)),
          const Espaco(16),
          BotaoPrincipal('Salvar', onPressed: () {
            setFolha(() => erroMarca = marca.text.trim().isEmpty ? 'Informe a marca.' : null);
            if (erroMarca != null) return;
            final e = estado.adicionarEquipamento(
              clienteId: clienteId,
              tipo: tipo,
              marca: marca.text,
              btu: int.parse(btu),
              ambiente: ambiente.text,
              gas: gas,
            );
            Navigator.pop(ctx, e);
          }),
        ],
      );
    });
  });
}

Future<String?> folhaEscolherCliente(BuildContext context) {
  final estado = EstadoProvider.ler(context);
  final busca = TextEditingController();
  return abrirFolha<String>(context, (ctx) {
    return StatefulBuilder(builder: (ctx, setFolha) {
      final termo = busca.text.trim().toLowerCase();
      final numeros = soNumeros(termo);
      final achados = estado.clientes
          .where((c) => c.nome.toLowerCase().contains(termo) || (numeros.isNotEmpty && c.telefone.contains(numeros)))
          .toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Escolher cliente', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
          const Espaco(14),
          TextField(
            controller: busca,
            onChanged: (_) => setFolha(() {}),
            decoration: decoracaoCampo('Buscar', dica: 'Nome ou telefone', sufixo: const Icon(Icons.search)),
          ),
          const Espaco(12),
          if (achados.isEmpty) const EstadoVazio('Nenhum cliente encontrado.', icone: Icons.person_search),
          for (final c in achados)
            ItemLista(
              titulo: c.nome,
              linhas: [telefoneBR(c.telefone)],
              inicio: Avatar(texto: iniciais(c.nome)),
              onTap: () => Navigator.pop(ctx, c.id),
            ),
          const Espaco(6),
          BotaoSecundario('Cadastrar novo cliente', icone: Icons.person_add_alt, onPressed: () async {
            final novo = await folhaNovoCliente(ctx);
            if (novo != null && ctx.mounted) Navigator.pop(ctx, novo.id);
          }),
        ],
      );
    });
  });
}

Future<bool> folhaNovaSaida(BuildContext context) async {
  final estado = EstadoProvider.ler(context);
  final descricao = TextEditingController();
  final valor = TextEditingController();
  var categoria = 'Material';
  String? erroDescricao;
  String? erroValor;
  final salvo = await abrirFolha<bool>(context, (ctx) {
    return StatefulBuilder(builder: (ctx, setFolha) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Registrar saída', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
          const Espaco(14),
          const Rotulo('Categoria'),
          Escolhas(
            opcoes: const ['Material', 'Combustível', 'Ferramenta', 'Outro'],
            selecionadas: {categoria},
            onTap: (v) => setFolha(() => categoria = v),
          ),
          const Espaco(14),
          TextField(
            key: const Key('saida-descricao'),
            controller: descricao,
            decoration: decoracaoCampo('Descrição *', dica: 'Ex.: 2 kg de gás R410A', erro: erroDescricao),
          ),
          const Espaco(12),
          TextField(
            key: const Key('saida-valor'),
            controller: valor,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: decoracaoCampo('Valor (R\$) *', dica: '0,00', erro: erroValor),
          ),
          const Espaco(16),
          BotaoPrincipal('Salvar', onPressed: () {
            final v = lerValor(valor.text);
            setFolha(() {
              erroDescricao = descricao.text.trim().isEmpty ? 'Descreva a saída.' : null;
              erroValor = v > 0 ? null : 'Informe um valor maior que zero.';
            });
            if (erroDescricao != null || erroValor != null) return;
            estado.registrarSaida(descricao: descricao.text, valor: v, categoria: categoria);
            Navigator.pop(ctx, true);
          }),
        ],
      );
    });
  });
  if (salvo == true && context.mounted) avisar(context, 'Saída registrada');
  return salvo == true;
}

class CartaoContato extends StatelessWidget {
  const CartaoContato({super.key, required this.cliente, required this.aoLigar, required this.aoWhatsapp});
  final Cliente cliente;
  final VoidCallback aoLigar;
  final VoidCallback aoWhatsapp;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(cliente.nome, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          Text(cliente.endereco.isEmpty ? 'Sem endereço' : cliente.endereco, style: const TextStyle(color: Cores.textoSuave)),
          Text(telefoneBR(cliente.telefone), style: const TextStyle(fontWeight: FontWeight.w600)),
          const Espaco(12),
          Row(
            children: [
              Expanded(child: BotaoSecundario('Ligar', icone: Icons.phone, altura: 44, onPressed: aoLigar)),
              const SizedBox(width: 10),
              Expanded(child: BotaoSecundario('WhatsApp', icone: Icons.chat_outlined, altura: 44, onPressed: aoWhatsapp)),
            ],
          ),
        ],
      ),
    );
  }
}

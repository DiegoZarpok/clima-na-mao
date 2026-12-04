import 'dart:typed_data';

import '../util/formatos.dart';

enum StatusOS { aberta, execucao, receber, paga }

extension StatusTexto on StatusOS {
  String get texto {
    switch (this) {
      case StatusOS.aberta:
        return 'Aberta';
      case StatusOS.execucao:
        return 'Em execução';
      case StatusOS.receber:
        return 'A receber';
      case StatusOS.paga:
        return 'Pago';
    }
  }
}

class Tecnico {
  Tecnico({required this.nome, required this.empresa, required this.telefone, required this.chavePix});
  String nome;
  String empresa;
  String telefone;
  String chavePix;
}

class Usuario {
  Usuario({required this.email, required this.senha, required this.tecnico});
  final String email;
  final String senha;
  final Tecnico tecnico;
}

class Cliente {
  Cliente({required this.id, required this.nome, required this.telefone, required this.endereco});
  final String id;
  String nome;
  String telefone;
  String endereco;
}

class Equipamento {
  Equipamento({
    required this.id,
    required this.clienteId,
    required this.tipo,
    required this.marca,
    required this.btu,
    required this.ambiente,
    required this.gas,
  });
  final String id;
  final String clienteId;
  String tipo;
  String marca;
  int btu;
  String ambiente;
  String gas;

  String get nome => '$tipo $marca ${milhar(btu)} BTU';
}

class ItemMaterial {
  ItemMaterial({required this.nome, required this.preco, this.qtd = 1});
  final String nome;
  final double preco;
  int qtd;

  double get subtotal => preco * qtd;

  ItemMaterial copia() => ItemMaterial(nome: nome, preco: preco, qtd: qtd);
}

class Foto {
  Foto({required this.rotulo, this.bytes});
  final String rotulo;
  final Uint8List? bytes;
}

class Pagamento {
  Pagamento({required this.forma, required this.valor, required this.data, this.parcelas = 1});
  final String forma;
  final double valor;
  final DateTime data;
  final int parcelas;
}

class OrdemServico {
  OrdemServico({
    required this.id,
    required this.clienteId,
    required this.equipamentoId,
    required this.tipo,
    required this.data,
    this.hora,
    required this.status,
    required this.problemas,
    this.descricao = '',
    required this.maoDeObra,
    required this.materiais,
    Set<int>? checklist,
    List<Foto>? fotos,
    this.observacao = '',
    this.pagamento,
  })  : checklist = checklist ?? <int>{},
        fotos = fotos ?? <Foto>[];

  final int id;
  final String clienteId;
  final String equipamentoId;
  final String tipo;
  final DateTime data;
  final String? hora;
  StatusOS status;
  final List<String> problemas;
  final String descricao;
  double maoDeObra;
  final List<ItemMaterial> materiais;
  final Set<int> checklist;
  final List<Foto> fotos;
  String observacao;
  Pagamento? pagamento;

  double get totalMateriais => materiais.fold(0, (soma, m) => soma + m.subtotal);
  double get total => maoDeObra + totalMateriais;
}

class Lancamento {
  Lancamento({
    required this.id,
    required this.entrada,
    required this.descricao,
    required this.valor,
    required this.data,
    required this.forma,
    this.osId,
  });
  final String id;
  final bool entrada;
  final String descricao;
  final double valor;
  final DateTime data;
  final String forma;
  final int? osId;
}

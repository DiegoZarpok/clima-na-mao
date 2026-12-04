import '../modelos/modelos.dart';
import '../util/regras.dart';

class DadosIniciais {
  DadosIniciais({
    required this.tecnicoDemo,
    required this.usuarios,
    required this.clientes,
    required this.equipamentos,
    required this.catalogo,
    required this.ordens,
    required this.caixa,
    required this.proximoIdOS,
  });
  final Tecnico tecnicoDemo;
  final List<Usuario> usuarios;
  final List<Cliente> clientes;
  final List<Equipamento> equipamentos;
  final List<ItemMaterial> catalogo;
  final List<OrdemServico> ordens;
  final List<Lancamento> caixa;
  final int proximoIdOS;
}

DateTime _diaDeAtendimento(DateTime base, int dias, int sentido) {
  var d = soData(base).add(Duration(days: dias));
  while (d.weekday == DateTime.sunday) {
    d = d.add(Duration(days: sentido));
  }
  return d;
}

DadosIniciais criarDadosIniciais({DateTime? agora}) {
  final base = agora ?? DateTime.now();
  final hojeAtendimento = _diaDeAtendimento(base, 0, -1);
  final proximoAtendimento = _diaDeAtendimento(base, 0, 1);
  final doisDiasAtras = _diaDeAtendimento(base, -2, -1);

  final tecnico = Tecnico(
    nome: 'Diego',
    empresa: 'Diego Climatização',
    telefone: '73999990000',
    chavePix: '(73) 99999-0000',
  );

  return DadosIniciais(
    tecnicoDemo: tecnico,
    usuarios: [Usuario(email: 'diego@climanamao.com', senha: '123456', tecnico: tecnico)],
    clientes: [
      Cliente(id: 'c1', nome: 'Maria Souza', telefone: '73988112233', endereco: 'Rua das Palmeiras, 120 - Centro, Itabuna'),
      Cliente(id: 'c2', nome: 'João Pereira', telefone: '73981234567', endereco: 'Av. Cinquentenário, 845 - Centro, Itabuna'),
      Cliente(id: 'c3', nome: 'Padaria Pão Quente', telefone: '73991112222', endereco: 'Rua Paulino Vieira, 33 - Góes Calmon, Itabuna'),
      Cliente(id: 'c4', nome: 'Ana Lima', telefone: '73987654321', endereco: 'Rua Rui Barbosa, 70 - São Caetano, Itabuna'),
    ],
    equipamentos: [
      Equipamento(id: 'e1', clienteId: 'c1', tipo: 'Split', marca: 'Samsung', btu: 12000, ambiente: 'Sala', gas: 'R410A'),
      Equipamento(id: 'e2', clienteId: 'c1', tipo: 'Split', marca: 'LG', btu: 9000, ambiente: 'Quarto', gas: 'R32'),
      Equipamento(id: 'e3', clienteId: 'c2', tipo: 'Split', marca: 'Midea', btu: 18000, ambiente: 'Escritório', gas: 'R410A'),
      Equipamento(id: 'e4', clienteId: 'c3', tipo: 'Piso-teto', marca: 'Elgin', btu: 36000, ambiente: 'Salão', gas: 'R410A'),
      Equipamento(id: 'e5', clienteId: 'c4', tipo: 'Janela', marca: 'Consul', btu: 7500, ambiente: 'Quarto', gas: 'R22'),
    ],
    catalogo: [
      ItemMaterial(nome: 'Gás R410A (kg)', preco: 90),
      ItemMaterial(nome: 'Gás R32 (kg)', preco: 85),
      ItemMaterial(nome: 'Filtro de ar', preco: 35),
      ItemMaterial(nome: 'Capacitor', preco: 45),
      ItemMaterial(nome: 'Tubo de cobre (m)', preco: 38),
      ItemMaterial(nome: 'Isolamento (m)', preco: 8),
      ItemMaterial(nome: 'Suporte', preco: 60),
      ItemMaterial(nome: 'Dreno (m)', preco: 6),
    ],
    ordens: [
      OrdemServico(
        id: 1001, clienteId: 'c1', equipamentoId: 'e1', tipo: 'Instalação', data: DateTime(2025, 2, 10),
        status: StatusOS.paga, problemas: ['Instalação nova'], descricao: 'Instalação com 3 m de tubulação.', maoDeObra: 300,
        materiais: [ItemMaterial(nome: 'Tubo de cobre (m)', preco: 38, qtd: 3), ItemMaterial(nome: 'Suporte', preco: 36)],
        fotos: [Foto(rotulo: 'Antes'), Foto(rotulo: 'Depois')],
        pagamento: Pagamento(forma: 'Pix', valor: 450, data: DateTime(2025, 2, 10)),
      ),
      OrdemServico(
        id: 1012, clienteId: 'c1', equipamentoId: 'e1', tipo: 'Limpeza', data: DateTime(2025, 9, 5),
        status: StatusOS.paga, problemas: ['Preventiva'], descricao: 'Higienização completa', maoDeObra: 180, materiais: [],
        fotos: [Foto(rotulo: 'Antes'), Foto(rotulo: 'Depois')],
        pagamento: Pagamento(forma: 'Dinheiro', valor: 180, data: DateTime(2025, 9, 5)),
      ),
      OrdemServico(
        id: 1020, clienteId: 'c1', equipamentoId: 'e1', tipo: 'Reparo', data: DateTime(2025, 11, 18),
        status: StatusOS.paga, problemas: ['Não liga'], descricao: 'Troca de capacitor', maoDeObra: 115,
        materiais: [ItemMaterial(nome: 'Capacitor', preco: 45)], fotos: [Foto(rotulo: 'Placa')],
        pagamento: Pagamento(forma: 'Pix', valor: 160, data: DateTime(2025, 11, 18)),
      ),
      OrdemServico(
        id: 1031, clienteId: 'c1', equipamentoId: 'e1', tipo: 'Manutenção', data: DateTime(2026, 3, 12),
        status: StatusOS.paga, problemas: ['Não gela'], descricao: 'Gás R410A, filtro', maoDeObra: 235,
        materiais: [ItemMaterial(nome: 'Gás R410A (kg)', preco: 90), ItemMaterial(nome: 'Filtro de ar', preco: 35)],
        fotos: [Foto(rotulo: 'Antes'), Foto(rotulo: 'Pressão'), Foto(rotulo: 'Depois')],
        pagamento: Pagamento(forma: 'Cartão de crédito', valor: 360, data: DateTime(2026, 3, 12)),
      ),
      OrdemServico(
        id: 1035, clienteId: 'c2', equipamentoId: 'e3', tipo: 'Limpeza', data: DateTime(2026, 6, 20),
        status: StatusOS.paga, problemas: ['Mau cheiro'], descricao: 'Higienização completa', maoDeObra: 200, materiais: [],
        pagamento: Pagamento(forma: 'Pix', valor: 200, data: DateTime(2026, 6, 20)),
      ),
      OrdemServico(
        id: 1038, clienteId: 'c3', equipamentoId: 'e4', tipo: 'Limpeza', data: doisDiasAtras,
        status: StatusOS.paga, problemas: ['Preventiva'], descricao: 'Limpeza da serpentina', maoDeObra: 280, materiais: [],
        fotos: [Foto(rotulo: 'Antes'), Foto(rotulo: 'Depois')],
        pagamento: Pagamento(forma: 'Pix', valor: 280, data: doisDiasAtras),
      ),
      OrdemServico(
        id: 1040, clienteId: 'c4', equipamentoId: 'e5', tipo: 'Reparo', data: hojeAtendimento, hora: '08:00',
        status: StatusOS.receber, problemas: ['Barulho'], descricao: 'Barulho no ventilador', maoDeObra: 150,
        materiais: [ItemMaterial(nome: 'Capacitor', preco: 45)], fotos: [Foto(rotulo: 'Antes')],
        observacao: 'Troca do capacitor do ventilador.',
      ),
      OrdemServico(
        id: 1041, clienteId: 'c3', equipamentoId: 'e4', tipo: 'Manutenção', data: hojeAtendimento, hora: '09:30',
        status: StatusOS.execucao, problemas: ['Não gela', 'Vazamento de água'], descricao: 'Pinga água no balcão', maoDeObra: 320,
        materiais: [ItemMaterial(nome: 'Gás R410A (kg)', preco: 90, qtd: 2), ItemMaterial(nome: 'Dreno (m)', preco: 6, qtd: 2)],
      ),
      OrdemServico(
        id: 1042, clienteId: 'c2', equipamentoId: 'e3', tipo: 'Manutenção', data: proximoAtendimento, hora: '11:00',
        status: StatusOS.aberta, problemas: ['Não gela'], descricao: 'Cliente diz que parou de gelar ontem', maoDeObra: 250,
        materiais: [ItemMaterial(nome: 'Filtro de ar', preco: 35)],
      ),
    ],
    caixa: [
      Lancamento(id: 'l1', entrada: true, descricao: 'OS #1001 · Maria Souza', valor: 450, data: DateTime(2025, 2, 10), forma: 'Pix', osId: 1001),
      Lancamento(id: 'l2', entrada: true, descricao: 'OS #1012 · Maria Souza', valor: 180, data: DateTime(2025, 9, 5), forma: 'Dinheiro', osId: 1012),
      Lancamento(id: 'l3', entrada: true, descricao: 'OS #1020 · Maria Souza', valor: 160, data: DateTime(2025, 11, 18), forma: 'Pix', osId: 1020),
      Lancamento(id: 'l4', entrada: true, descricao: 'OS #1031 · Maria Souza', valor: 360, data: DateTime(2026, 3, 12), forma: 'Cartão de crédito', osId: 1031),
      Lancamento(id: 'l5', entrada: true, descricao: 'OS #1035 · João Pereira', valor: 200, data: DateTime(2026, 6, 20), forma: 'Pix', osId: 1035),
      Lancamento(id: 'l8', entrada: true, descricao: 'OS #1038 · Padaria Pão Quente', valor: 280, data: doisDiasAtras, forma: 'Pix', osId: 1038),
      Lancamento(id: 'l6', entrada: false, descricao: 'Compra de gás R410A (2 kg)', valor: 140, data: soData(base).subtract(const Duration(days: 3)), forma: 'Material'),
      Lancamento(id: 'l7', entrada: false, descricao: 'Combustível', valor: 80, data: soData(base), forma: 'Combustível'),
    ],
    proximoIdOS: 1043,
  );
}

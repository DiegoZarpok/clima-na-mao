import 'package:flutter/widgets.dart';

import '../dados/dados_iniciais.dart';
import '../modelos/modelos.dart';
import '../util/regras.dart';

class AppEstado extends ChangeNotifier {
  AppEstado({DateTime? agora}) {
    _carregar(criarDadosIniciais(agora: agora));
  }

  late List<Usuario> usuarios;
  late List<Cliente> clientes;
  late List<Equipamento> equipamentos;
  late List<ItemMaterial> catalogo;
  late List<OrdemServico> ordens;
  late List<Lancamento> caixa;
  late int _proximoIdOS;
  Usuario? usuarioLogado;
  int _contador = 0;

  void _carregar(DadosIniciais d) {
    usuarios = d.usuarios;
    clientes = d.clientes;
    equipamentos = d.equipamentos;
    catalogo = d.catalogo;
    ordens = d.ordens;
    caixa = d.caixa;
    _proximoIdOS = d.proximoIdOS;
  }

  String _novoId(String prefixo) {
    _contador++;
    return '$prefixo${DateTime.now().microsecondsSinceEpoch}$_contador';
  }

  bool get logado => usuarioLogado != null;
  Tecnico get tecnico => usuarioLogado!.tecnico;

  String? entrar(String email, String senha) {
    final e = email.trim().toLowerCase();
    for (final u in usuarios) {
      if (u.email == e && u.senha == senha) {
        usuarioLogado = u;
        notifyListeners();
        return null;
      }
    }
    return 'E-mail ou senha incorretos. Confira e tente de novo.';
  }

  void sair() {
    usuarioLogado = null;
    notifyListeners();
  }

  bool emailJaCadastrado(String email) => usuarios.any((u) => u.email == email.trim().toLowerCase());

  Usuario criarConta({
    required String nome,
    required String email,
    required String telefone,
    required String empresa,
    required String chavePix,
    required String senha,
  }) {
    final usuario = Usuario(
      email: email.trim().toLowerCase(),
      senha: senha,
      tecnico: Tecnico(nome: nome.trim(), empresa: empresa.trim(), telefone: telefone, chavePix: chavePix.trim()),
    );
    usuarios.add(usuario);
    notifyListeners();
    return usuario;
  }

  Cliente cliente(String id) => clientes.firstWhere((c) => c.id == id);
  Equipamento equipamento(String id) => equipamentos.firstWhere((e) => e.id == id);
  OrdemServico? ordem(int id) {
    for (final o in ordens) {
      if (o.id == id) return o;
    }
    return null;
  }

  List<Equipamento> equipamentosDo(String clienteId) => equipamentos.where((e) => e.clienteId == clienteId).toList();

  List<OrdemServico> ordensDoEquipamento(String equipamentoId) {
    final lista = ordens.where((o) => o.equipamentoId == equipamentoId).toList();
    lista.sort((a, b) => b.data.compareTo(a.data));
    return lista;
  }

  List<OrdemServico> ordensDoCliente(String clienteId) {
    final lista = ordens.where((o) => o.clienteId == clienteId).toList();
    lista.sort((a, b) => b.data.compareTo(a.data));
    return lista;
  }

  List<OrdemServico> get pendentes {
    final lista = ordens.where((o) => o.status != StatusOS.paga).toList();
    lista.sort((a, b) {
      final c = a.data.compareTo(b.data);
      return c != 0 ? c : (a.hora ?? '').compareTo(b.hora ?? '');
    });
    return lista;
  }

  int get servicosHoje => ordens.where((o) => soData(o.data) == hoje()).length;

  double get aReceber => ordens.where((o) => o.status == StatusOS.receber).fold(0.0, (s, o) => s + o.total);

  double get caixaHoje =>
      caixa.where((l) => soData(l.data) == hoje()).fold(0.0, (s, l) => s + (l.entrada ? l.valor : -l.valor));

  Cliente adicionarCliente({required String nome, required String telefone, required String endereco}) {
    final c = Cliente(id: _novoId('c'), nome: nome.trim(), telefone: telefone, endereco: endereco.trim());
    clientes.add(c);
    notifyListeners();
    return c;
  }

  Equipamento adicionarEquipamento({
    required String clienteId,
    required String tipo,
    required String marca,
    required int btu,
    required String ambiente,
    required String gas,
  }) {
    final e = Equipamento(
      id: _novoId('e'),
      clienteId: clienteId,
      tipo: tipo,
      marca: marca.trim(),
      btu: btu,
      ambiente: ambiente.trim().isEmpty ? 'Não informado' : ambiente.trim(),
      gas: gas,
    );
    equipamentos.add(e);
    notifyListeners();
    return e;
  }

  OrdemServico criarOS({
    required String clienteId,
    required String equipamentoId,
    required String tipo,
    required DateTime data,
    required String hora,
    required List<String> problemas,
    required String descricao,
    required double maoDeObra,
    required List<ItemMaterial> materiais,
  }) {
    final os = OrdemServico(
      id: _proximoIdOS++,
      clienteId: clienteId,
      equipamentoId: equipamentoId,
      tipo: tipo,
      data: soData(data),
      hora: hora,
      status: StatusOS.aberta,
      problemas: List.of(problemas),
      descricao: descricao.trim(),
      maoDeObra: maoDeObra,
      materiais: materiais.map((m) => m.copia()).toList(),
    );
    ordens.add(os);
    notifyListeners();
    return os;
  }

  void iniciarExecucao(OrdemServico os) {
    os.status = StatusOS.execucao;
    notifyListeners();
  }

  void concluirServico(OrdemServico os) {
    os.status = StatusOS.receber;
    notifyListeners();
  }

  void registrarPagamento(OrdemServico os, {required String forma, int parcelas = 1}) {
    final agora = hoje();
    os.status = StatusOS.paga;
    os.pagamento = Pagamento(forma: forma, valor: os.total, data: agora, parcelas: parcelas);
    caixa.add(Lancamento(
      id: _novoId('l'),
      entrada: true,
      descricao: 'OS #${os.id} · ${cliente(os.clienteId).nome}',
      valor: os.total,
      data: agora,
      forma: parcelas > 1 ? '$forma ${parcelas}x' : forma,
      osId: os.id,
    ));
    notifyListeners();
  }

  void registrarSaida({required String descricao, required double valor, required String categoria}) {
    caixa.add(Lancamento(
      id: _novoId('l'),
      entrada: false,
      descricao: descricao.trim(),
      valor: valor,
      data: hoje(),
      forma: categoria,
    ));
    notifyListeners();
  }

  void atualizar() => notifyListeners();
}

class EstadoProvider extends InheritedNotifier<AppEstado> {
  const EstadoProvider({super.key, required AppEstado estado, required super.child}) : super(notifier: estado);

  static AppEstado of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EstadoProvider>()!.notifier!;

  static AppEstado ler(BuildContext context) =>
      context.getInheritedWidgetOfExactType<EstadoProvider>()!.notifier!;
}

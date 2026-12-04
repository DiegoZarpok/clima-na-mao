import 'package:flutter/material.dart';

import '../componentes/bloco_materiais.dart';
import '../componentes/cadastros.dart';
import '../componentes/componentes.dart';
import '../estado/app_estado.dart';
import '../modelos/modelos.dart';
import '../rotas.dart';
import '../tema/cores.dart';
import '../util/formatos.dart';
import '../util/regras.dart';

class TelaNovaOS extends StatefulWidget {
  const TelaNovaOS({super.key, this.equipamentoId});
  final String? equipamentoId;

  @override
  State<TelaNovaOS> createState() => _TelaNovaOSState();
}

class _TelaNovaOSState extends State<TelaNovaOS> {
  int _etapa = 1;
  String? _clienteId;
  String? _equipamentoId;
  String? _tipo;
  final Set<String> _problemas = {};
  final _descricao = TextEditingController();
  final _mao = TextEditingController();
  late DateTime _data;
  String? _hora;
  final List<ItemMaterial> _materiais = [];
  final Map<String, String?> _erros = {};

  static const _nomesEtapas = ['Cliente e equipamento', 'O que está acontecendo?', 'Orçamento', 'Revisar e abrir'];

  @override
  void initState() {
    super.initState();
    _data = proximoDiaComHorario();
    final vagas = horariosDisponiveis(_data);
    _hora = vagas.isEmpty ? null : vagas.first;
    if (widget.equipamentoId != null) {
      final estado = EstadoProvider.ler(context);
      _equipamentoId = widget.equipamentoId;
      _clienteId = estado.equipamento(widget.equipamentoId!).clienteId;
    }
  }

  @override
  void dispose() {
    _descricao.dispose();
    _mao.dispose();
    super.dispose();
  }

  void _voltar() {
    if (_etapa > 1) {
      setState(() => _etapa--);
    } else {
      Navigator.pop(context);
    }
  }

  void _escolherCliente() async {
    final id = await folhaEscolherCliente(context);
    if (id == null || !mounted) return;
    final equips = EstadoProvider.ler(context).equipamentosDo(id);
    setState(() {
      _clienteId = id;
      _equipamentoId = equips.length == 1 ? equips.first.id : null;
      _erros.remove('cliente');
    });
  }

  Future<void> _escolherData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: hoje(),
      lastDate: hoje().add(const Duration(days: 365)),
      selectableDayPredicate: (d) => horaDeFechar(d) != null && horariosDisponiveis(d).isNotEmpty,
      helpText: 'Data do atendimento',
      cancelText: 'Cancelar',
      confirmText: 'Escolher',
    );
    if (escolhida == null) return;
    setState(() {
      _data = soData(escolhida);
      final vagas = horariosDisponiveis(_data);
      if (!vagas.contains(_hora)) _hora = vagas.isEmpty ? null : vagas.first;
      _erros.remove('agenda');
    });
  }

  void _continuar() {
    setState(() {
      _erros.clear();
      if (_etapa == 1) {
        if (_clienteId == null) _erros['cliente'] = 'Escolha o cliente para continuar.';
        if (_clienteId != null && _equipamentoId == null) _erros['equipamento'] = 'Escolha o equipamento.';
        if (_tipo == null) _erros['tipo'] = 'Escolha o tipo de serviço.';
      }
      if (_etapa == 2) {
        if (_problemas.isEmpty && _descricao.text.trim().isEmpty) _erros['problema'] = 'Marque um problema ou escreva uma observação.';
        if (!agendamentoValido(_data, _hora)) _erros['agenda'] = 'Escolha um dia e horário de atendimento.';
      }
      if (_erros.isEmpty) {
        _etapa++;
        if (_etapa == 3 && _mao.text.isEmpty) _mao.text = valorParaCampo(maoDeObraSugerida[_tipo] ?? 0);
      }
    });
    if (_erros.isNotEmpty) avisar(context, 'Complete os campos destacados');
  }

  void _abrir() {
    final estado = EstadoProvider.ler(context);
    final os = estado.criarOS(
      clienteId: _clienteId!,
      equipamentoId: _equipamentoId!,
      tipo: _tipo!,
      data: _data,
      hora: _hora!,
      problemas: _problemas.toList(),
      descricao: _descricao.text,
      maoDeObra: lerValor(_mao.text),
      materiais: _materiais,
    );
    Navigator.pushReplacementNamed(context, Rotas.os, arguments: os.id);
    avisar(context, 'OS #${os.id} aberta com sucesso');
  }

  List<Widget> _etapa1(AppEstado estado) {
    final cliente = _clienteId == null ? null : estado.cliente(_clienteId!);
    final widgets = <Widget>[
      const Rotulo('Cliente'),
      ItemLista(
        key: const Key('escolher-cliente'),
        titulo: cliente?.nome ?? 'Escolher cliente',
        linhas: [cliente == null ? 'Buscar ou cadastrar' : telefoneBR(cliente.telefone)],
        inicio: cliente == null ? null : Avatar(texto: iniciais(cliente.nome)),
        fim: Text(cliente == null ? '' : 'Trocar', style: const TextStyle(color: Cores.primaria, fontWeight: FontWeight.w600)),
        onTap: _escolherCliente,
      ),
      MensagemErro(_erros['cliente']),
    ];
    if (cliente != null) {
      widgets.addAll([
        const Espaco(10),
        const Rotulo('Equipamento'),
        for (final e in estado.equipamentosDo(cliente.id))
          ItemLista(
            key: Key('escolher-${e.id}'),
            titulo: e.nome,
            linhas: [e.ambiente],
            selecionado: _equipamentoId == e.id,
            fim: _equipamentoId == e.id ? const Icon(Icons.check_circle, color: Cores.primaria) : null,
            onTap: () => setState(() {
              _equipamentoId = e.id;
              _erros.remove('equipamento');
            }),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () async {
              final novo = await folhaNovoEquipamento(context, cliente.id);
              if (novo != null && mounted) setState(() => _equipamentoId = novo.id);
            },
            icon: const Icon(Icons.add),
            label: const Text('Novo equipamento'),
          ),
        ),
        MensagemErro(_erros['equipamento']),
      ]);
      if (_equipamentoId != null) {
        final historico = estado.ordensDoEquipamento(_equipamentoId!);
        widgets.add(CaixaDica('Endereço, telefone e modelo preenchidos do cadastro. ${historico.isEmpty ? 'Primeira visita neste equipamento.' : 'Última visita: ${mesAno(historico.first.data)} (${historico.first.tipo}).'}'));
      }
    }
    widgets.addAll([
      const Espaco(8),
      const Rotulo('Tipo de serviço'),
      Escolhas(
        opcoes: tiposServico,
        selecionadas: {if (_tipo != null) _tipo!},
        onTap: (v) => setState(() {
          if (_tipo != v) _mao.clear();
          _tipo = v;
          _erros.remove('tipo');
        }),
      ),
      MensagemErro(_erros['tipo']),
    ]);
    return widgets;
  }

  List<Widget> _etapa2() {
    final vagas = horariosDisponiveis(_data);
    return [
      const Rotulo('Problema relatado (toque em um ou mais)'),
      Escolhas(
        opcoes: problemasComuns,
        selecionadas: _problemas,
        onTap: (v) => setState(() {
          _problemas.contains(v) ? _problemas.remove(v) : _problemas.add(v);
          _erros.remove('problema');
        }),
      ),
      MensagemErro(_erros['problema']),
      const Espaco(14),
      TextField(
        controller: _descricao,
        maxLines: 3,
        decoration: decoracaoCampo('Observação (opcional)', dica: 'Ex.: pinga água desde ontem'),
      ),
      const Espaco(14),
      const CaixaDica('Atendimento de segunda a sexta, das 07:00 às 19:00, e sábado, das 07:00 às 12:00. Domingo fechado. Não é possível agendar em datas que já passaram.'),
      const Rotulo('Data'),
      ItemLista(
        key: const Key('escolher-data'),
        titulo: dataBR(_data),
        linhas: [dataExtenso(_data)],
        inicio: const Avatar(icone: Icons.calendar_month),
        fim: const Text('Alterar', style: TextStyle(color: Cores.primaria, fontWeight: FontWeight.w600)),
        onTap: _escolherData,
      ),
      const Rotulo('Hora'),
      if (vagas.isEmpty) const CaixaDica('Não há mais horários neste dia. Escolha outra data.', alerta: true),
      Escolhas(
        opcoes: vagas,
        selecionadas: {if (_hora != null) _hora!},
        onTap: (v) => setState(() {
          _hora = v;
          _erros.remove('agenda');
        }),
      ),
      MensagemErro(_erros['agenda']),
    ];
  }

  List<Widget> _etapa3(AppEstado estado) {
    final total = lerValor(_mao.text) + _materiais.fold<double>(0, (s, m) => s + m.subtotal);
    return [
      CaixaDica('Valor sugerido para ${(_tipo ?? '').toLowerCase()}. Você pode mudar.'),
      TextField(
        key: const Key('mao-de-obra'),
        controller: _mao,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onChanged: (_) => setState(() {}),
        decoration: decoracaoCampo('Mão de obra (R\$)'),
      ),
      BlocoMateriais(titulo: 'Materiais previstos', lista: _materiais, catalogo: estado.catalogo, aoMudar: () => setState(() {})),
      const Espaco(14),
      Cartao(
        child: Row(
          children: [
            const Expanded(child: Text('Total estimado', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
            Text(dinheiro(total), key: const Key('total-estimado'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    ];
  }

  Widget _blocoRevisao(String titulo, int etapa, List<Widget> filhos) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Cartao(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Rotulo(titulo)),
                TextButton(onPressed: () => setState(() => _etapa = etapa), child: const Text('Editar')),
              ],
            ),
            ...filhos,
          ],
        ),
      ),
    );
  }

  List<Widget> _etapa4(AppEstado estado) {
    final cliente = estado.cliente(_clienteId!);
    final equipamento = estado.equipamento(_equipamentoId!);
    return [
      _blocoRevisao('Cliente', 1, [
        Text(cliente.nome, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text(cliente.endereco, style: const TextStyle(color: Cores.textoSuave)),
        const Espaco(6),
        Text('${equipamento.nome} · ${equipamento.ambiente}'),
        const Espaco(6),
        Etiqueta(_tipo!),
      ]),
      _blocoRevisao('Atendimento', 2, [
        Text(_problemas.isEmpty ? '-' : _problemas.join(', ')),
        if (_descricao.text.trim().isNotEmpty) Text(_descricao.text.trim(), style: const TextStyle(color: Cores.textoSuave)),
        const Espaco(6),
        Text('${dataBR(_data)} às $_hora'),
      ]),
      _blocoRevisao('Orçamento', 3, [ResumoValores(maoDeObra: lerValor(_mao.text), materiais: _materiais)]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoProvider.of(context);
    final List<Widget> campos;
    switch (_etapa) {
      case 1:
        campos = _etapa1(estado);
        break;
      case 2:
        campos = _etapa2();
        break;
      case 3:
        campos = _etapa3(estado);
        break;
      default:
        campos = _etapa4(estado);
    }
    return Scaffold(
      appBar: barraTopo('Nova ordem de serviço', subtitulo: 'Etapa $_etapa de 4 · ${_nomesEtapas[_etapa - 1]}', aoVoltar: _voltar),
      body: Conteudo(
        rodape: true,
        children: [BarraEtapas(atual: _etapa, total: 4), const Espaco(16), ...campos],
      ),
      bottomNavigationBar: BarraAcao(children: [
        _etapa < 4
            ? BotaoPrincipal('Continuar', key: const Key('os-continuar'), onPressed: _continuar)
            : BotaoPrincipal('Abrir ordem de serviço', key: const Key('os-abrir'), icone: Icons.check, onPressed: _abrir),
      ]),
    );
  }
}

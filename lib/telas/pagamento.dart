import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../componentes/componentes.dart';
import '../estado/app_estado.dart';
import '../modelos/modelos.dart';
import '../rotas.dart';
import '../tema/cores.dart';
import '../util/formatos.dart';
import '../util/regras.dart';
import 'os_detalhe.dart';

class TelaPagamento extends StatefulWidget {
  const TelaPagamento({super.key, required this.osId});
  final int osId;

  @override
  State<TelaPagamento> createState() => _TelaPagamentoState();
}

class _TelaPagamentoState extends State<TelaPagamento> {
  String? _forma;
  int _parcelas = 1;
  bool _erroForma = false;
  final _recebido = TextEditingController();

  @override
  void dispose() {
    _recebido.dispose();
    super.dispose();
  }

  Future<void> _confirmar(OrdemServico os) async {
    if (_forma == null) {
      setState(() => _erroForma = true);
      avisar(context, 'Escolha a forma de pagamento');
      return;
    }
    if (_forma == 'Dinheiro' && _recebido.text.isNotEmpty && lerValor(_recebido.text) < os.total) {
      avisar(context, 'O valor recebido é menor que o total');
      return;
    }
    final parcelas = _forma == 'Cartão de crédito' ? _parcelas : 1;
    final detalhe = parcelas > 1 ? ' em ${textoParcelas(os.total, parcelas)}' : '';
    final ok = await confirmar(
      context,
      'Confirmar recebimento?',
      '${dinheiro(os.total)} via $_forma$detalhe. O valor vai entrar no caixa.',
      'Confirmar',
    );
    if (!ok || !mounted) return;
    EstadoProvider.ler(context).registrarPagamento(os, forma: _forma!, parcelas: parcelas);
    Navigator.pushReplacementNamed(context, Rotas.recibo, arguments: os.id);
  }

  List<Widget> _detalheForma(OrdemServico os, AppEstado estado) {
    switch (_forma) {
      case 'Pix':
        return [
          const Espaco(14),
          Cartao(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Rotulo('Sua chave Pix'),
                      Text(estado.tecnico.chavePix, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: BotaoSecundario('Copiar', icone: Icons.copy, altura: 44, onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: estado.tecnico.chavePix));
                    if (mounted) avisar(context, 'Chave Pix copiada');
                  }),
                ),
              ],
            ),
          ),
        ];
      case 'Dinheiro':
        final troco = lerValor(_recebido.text) - os.total;
        return [
          const Espaco(14),
          TextField(
            key: const Key('valor-recebido'),
            controller: _recebido,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: decoracaoCampo('Valor recebido (R\$)', dica: valorParaCampo(os.total)),
          ),
          const Espaco(10),
          if (_recebido.text.isEmpty)
            const CaixaDica('Digite quanto o cliente entregou para calcular o troco.')
          else if (troco < 0)
            CaixaDica('Faltam ${dinheiro(-troco)}.', alerta: true)
          else
            CaixaDica('Troco: ${dinheiro(troco)}', key: const Key('troco')),
        ];
      case 'Cartão de crédito':
        final maximo = maxParcelas(os.total);
        if (_parcelas > maximo) _parcelas = 1;
        return [
          const TituloSecao('Parcelamento sem juros'),
          CaixaDica('Até 10x acima de R\$ 800,00; até 6x até R\$ 500,00; demais valores em até 5x. Este serviço: até ${maximo}x.'),
          for (var n = 1; n <= maximo; n++)
            ItemLista(
              key: Key('parcela-$n'),
              titulo: '${n}x de ${dinheiro(os.total / n)}',
              linhas: [n == 1 ? 'À vista' : 'Sem juros · total ${dinheiro(os.total)}'],
              selecionado: _parcelas == n,
              fim: _parcelas == n ? const Icon(Icons.check_circle, color: Cores.primaria) : null,
              onTap: () => setState(() => _parcelas = n),
            ),
        ];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoProvider.of(context);
    final os = estado.ordem(widget.osId);
    if (os == null) return const TelaNaoEncontrada();
    if (os.status != StatusOS.receber) return TelaOS(osId: os.id);
    final cliente = estado.cliente(os.clienteId);
    return Scaffold(
      appBar: barraTopo('Pagamento', subtitulo: 'OS #${os.id} · ${cliente.nome}'),
      body: Conteudo(
        rodape: true,
        children: [
          Cartao(child: ResumoValores(maoDeObra: os.maoDeObra, materiais: os.materiais)),
          const TituloSecao('Forma de pagamento'),
          Escolhas(
            opcoes: formasPagamento,
            selecionadas: {if (_forma != null) _forma!},
            onTap: (v) => setState(() {
              _forma = v;
              _parcelas = 1;
              _erroForma = false;
            }),
          ),
          if (_erroForma) const MensagemErro('Escolha como o cliente pagou.'),
          ..._detalheForma(os, estado),
        ],
      ),
      bottomNavigationBar: BarraAcao(children: [
        BotaoPrincipal(
          'Confirmar recebimento de ${dinheiro(os.total)}',
          key: const Key('confirmar-pagamento'),
          cor: Cores.verde,
          onPressed: () => _confirmar(os),
        ),
      ]),
    );
  }
}

import 'package:flutter/material.dart';

import '../componentes/acoes.dart';
import '../componentes/cadastros.dart';
import '../componentes/componentes.dart';
import '../estado/app_estado.dart';
import '../modelos/modelos.dart';
import '../rotas.dart';
import '../tema/cores.dart';
import '../util/formatos.dart';

class TelaNaoEncontrada extends StatelessWidget {
  const TelaNaoEncontrada({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: barraTopo('Não encontrado'),
      body: Conteudo(children: [
        const EstadoVazio('Esta página não existe mais.', icone: Icons.search_off),
        BotaoPrincipal('Ir para o início', onPressed: () => Navigator.pushNamedAndRemoveUntil(context, Rotas.principal, (r) => false)),
      ]),
    );
  }
}

class TelaOS extends StatelessWidget {
  const TelaOS({super.key, required this.osId});
  final int osId;

  @override
  Widget build(BuildContext context) {
    final estado = EstadoProvider.of(context);
    final os = estado.ordem(osId);
    if (os == null) return const TelaNaoEncontrada();
    final cliente = estado.cliente(os.clienteId);
    final equipamento = estado.equipamento(os.equipamentoId);
    final posicao = StatusOS.values.indexOf(os.status);
    const nomes = ['Aberta', 'Execução', 'A receber', 'Paga'];

    Widget acao;
    switch (os.status) {
      case StatusOS.aberta:
        acao = BotaoPrincipal('Iniciar execução', key: const Key('iniciar-execucao'), onPressed: () {
          estado.iniciarExecucao(os);
          Navigator.pushNamed(context, Rotas.execucao, arguments: os.id);
          avisar(context, 'Execução iniciada');
        });
        break;
      case StatusOS.execucao:
        acao = BotaoPrincipal('Continuar execução', key: const Key('continuar-execucao'),
            onPressed: () => Navigator.pushNamed(context, Rotas.execucao, arguments: os.id));
        break;
      case StatusOS.receber:
        acao = BotaoPrincipal('Registrar pagamento', key: const Key('registrar-pagamento'), icone: Icons.attach_money, cor: Cores.verde,
            onPressed: () => Navigator.pushNamed(context, Rotas.pagamento, arguments: os.id));
        break;
      case StatusOS.paga:
        acao = BotaoSecundario('Ver recibo', onPressed: () => Navigator.pushNamed(context, Rotas.recibo, arguments: os.id));
        break;
    }

    return Scaffold(
      appBar: barraTopo('OS #${os.id}', subtitulo: cliente.nome, acoes: [
        Padding(padding: const EdgeInsets.only(right: 14), child: Center(child: EtiquetaStatus(os.status))),
      ]),
      body: Conteudo(
        rodape: true,
        children: [
          Cartao(
            child: Row(
              children: [
                for (var i = 0; i < 4; i++)
                  Expanded(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: i <= posicao ? Cores.primaria : Cores.borda,
                          foregroundColor: i <= posicao ? Colors.white : Cores.textoSuave,
                          child: i < posicao || os.status == StatusOS.paga
                              ? const Icon(Icons.check, size: 15)
                              : Text('${i + 1}', style: const TextStyle(fontSize: 12.5)),
                        ),
                        const Espaco(4),
                        Text(nomes[i],
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: i == posicao ? FontWeight.w700 : FontWeight.w400,
                              color: i == posicao ? Cores.texto : Cores.textoSuave,
                            )),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const TituloSecao('Cliente e equipamento'),
          CartaoContato(
            cliente: cliente,
            aoLigar: () => ligar(context, cliente.telefone),
            aoWhatsapp: () => whatsapp(context, cliente.telefone),
          ),
          const Espaco(10),
          ItemLista(
            titulo: equipamento.nome,
            linhas: const ['Ver histórico do equipamento'],
            inicio: const Avatar(icone: Icons.ac_unit),
            fim: const Icon(Icons.chevron_right, color: Cores.textoSuave),
            onTap: () => Navigator.pushNamed(context, Rotas.equipamento, arguments: equipamento.id),
          ),
          const TituloSecao('Serviço'),
          Cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Etiqueta(os.tipo),
                  const SizedBox(width: 8),
                  Text('${dataBR(os.data)}${os.hora == null ? '' : ' às ${os.hora}'}', style: const TextStyle(color: Cores.textoSuave)),
                ]),
                const Espaco(8),
                Text('Problema: ${os.problemas.isEmpty ? '-' : os.problemas.join(', ')}'),
                if (os.descricao.isNotEmpty) Text(os.descricao, style: const TextStyle(color: Cores.textoSuave)),
                if (os.observacao.isNotEmpty) ...[const Espaco(6), Text('Observação técnica: ${os.observacao}')],
                if (os.fotos.isNotEmpty) ...[const Espaco(6), Text('${os.fotos.length} foto(s) registradas', style: const TextStyle(color: Cores.textoSuave))],
              ],
            ),
          ),
          const TituloSecao('Valores'),
          Cartao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ResumoValores(maoDeObra: os.maoDeObra, materiais: os.materiais),
                if (os.pagamento != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Pago via ${os.pagamento!.forma}${os.pagamento!.parcelas > 1 ? ' em ${os.pagamento!.parcelas}x' : ''} em ${dataBR(os.pagamento!.data)}',
                      style: const TextStyle(color: Cores.verde, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BarraAcao(children: [acao]),
    );
  }
}

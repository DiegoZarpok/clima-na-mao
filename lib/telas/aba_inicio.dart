import 'package:flutter/material.dart';

import '../componentes/cartao_os.dart';
import '../componentes/componentes.dart';
import '../estado/app_estado.dart';
import '../modelos/modelos.dart';
import '../rotas.dart';
import '../tema/cores.dart';
import '../util/formatos.dart';
import '../util/regras.dart';

class AbaInicio extends StatelessWidget {
  const AbaInicio({super.key, required this.aoIrPara});
  final void Function(int aba, {StatusOS? filtro}) aoIrPara;

  Future<void> _sair(BuildContext context) async {
    final ok = await confirmar(context, 'Sair da conta?', 'Você vai voltar para a tela de entrada.', 'Sair');
    if (!ok || !context.mounted) return;
    EstadoProvider.ler(context).sair();
    Navigator.pushNamedAndRemoveUntil(context, Rotas.entrar, (r) => false);
    avisar(context, 'Você saiu da conta');
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoProvider.of(context);
    final tecnico = estado.tecnico;
    final pendentes = estado.pendentes;
    final caixaHoje = estado.caixaHoje;
    return Scaffold(
      appBar: barraTopo('Olá, ${tecnico.nome}', subtitulo: dataExtenso(hoje()), voltar: false),
      body: Conteudo(
        children: [
          Text(
            pendentes.isEmpty ? 'Tudo em dia por aqui.' : 'Você tem ${pendentes.length} atendimento(s) em aberto.',
            style: const TextStyle(color: Cores.textoSuave, fontSize: 15),
          ),
          const Espaco(12),
          Row(
            children: [
              Indicador(valor: '${estado.servicosHoje}', rotulo: 'serviços hoje'),
              const SizedBox(width: 8),
              Indicador(
                valor: dinheiroCurto(estado.aReceber),
                rotulo: 'a receber',
                cor: Cores.vermelho,
                onTap: () => aoIrPara(2, filtro: StatusOS.receber),
              ),
              const SizedBox(width: 8),
              Indicador(
                valor: dinheiroCurto(caixaHoje),
                rotulo: 'caixa hoje',
                cor: caixaHoje < 0 ? Cores.vermelho : Cores.verde,
                onTap: () => aoIrPara(3),
              ),
            ],
          ),
          const Espaco(14),
          BotaoPrincipal('Nova ordem de serviço', icone: Icons.add, onPressed: () => Navigator.pushNamed(context, Rotas.novaOS)),
          TituloSecao('Atendimentos em aberto', acao: 'Ver todos', onAcao: () => aoIrPara(2)),
          if (pendentes.isEmpty)
            const EstadoVazio('Nenhum atendimento em aberto. Toque em "Nova ordem de serviço" para começar.', icone: Icons.check_circle_outline)
          else
            for (final os in pendentes) CartaoOS(os),
          const Espaco(14),
          Cartao(
            child: Row(
              children: [
                Avatar(texto: iniciais(tecnico.nome)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tecnico.empresa, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(estado.usuarioLogado!.email, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Cores.textoSuave)),
                    ],
                  ),
                ),
                SizedBox(
                  width: 90,
                  child: BotaoSecundario('Sair', key: const Key('botao-sair'), altura: 44, onPressed: () => _sair(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

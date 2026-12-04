import 'package:flutter/material.dart';

import '../componentes/acoes.dart';
import '../componentes/componentes.dart';
import '../estado/app_estado.dart';
import '../modelos/modelos.dart';
import '../rotas.dart';
import '../tema/cores.dart';
import '../util/formatos.dart';
import '../util/regras.dart';
import 'os_detalhe.dart';

class TelaRecibo extends StatelessWidget {
  const TelaRecibo({super.key, required this.osId});
  final int osId;

  String _textoWhatsapp(AppEstado estado, OrdemServico os) {
    final c = estado.cliente(os.clienteId);
    final e = estado.equipamento(os.equipamentoId);
    final p = os.pagamento!;
    return [
      '*Recibo - ${estado.tecnico.empresa}*',
      'OS #${os.id} · ${os.tipo}',
      'Cliente: ${c.nome}',
      'Equipamento: ${e.nome} (${e.ambiente})',
      'Data: ${dataBR(os.data)}',
      'Mão de obra: ${dinheiro(os.maoDeObra)}',
      for (final m in os.materiais) '${m.nome} x${m.qtd}: ${dinheiro(m.subtotal)}',
      '*Total: ${dinheiro(os.total)}*',
      'Pago via ${p.forma}${p.parcelas > 1 ? ' em ${textoParcelas(p.valor, p.parcelas)}' : ''} em ${dataBR(p.data)}',
      'Obrigado pela confiança!',
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoProvider.of(context);
    final os = estado.ordem(osId);
    if (os == null || os.pagamento == null) return const TelaNaoEncontrada();
    final cliente = estado.cliente(os.clienteId);
    final equipamento = estado.equipamento(os.equipamentoId);
    final p = os.pagamento!;
    return Scaffold(
      appBar: barraTopo('Recibo', subtitulo: 'OS #${os.id}'),
      body: Conteudo(
        rodape: true,
        children: [
          Cartao(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: Cores.verdeClaro,
                  child: Icon(Icons.check, color: Cores.verde, size: 34),
                ),
                const Espaco(10),
                const Text('Pagamento registrado', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                Text('${estado.tecnico.empresa} · ${telefoneBR(estado.tecnico.telefone)}',
                    textAlign: TextAlign.center, style: const TextStyle(color: Cores.textoSuave)),
                const Espaco(14),
                LinhaValor('Cliente', cliente.nome),
                LinhaValor('Equipamento', equipamento.nome),
                LinhaValor('Serviço', '${os.tipo} · ${dataBR(os.data)}'),
                const Espaco(8),
                ResumoValores(maoDeObra: os.maoDeObra, materiais: os.materiais),
                LinhaValor('Pago via', p.forma),
                if (p.parcelas > 1) LinhaValor('Parcelamento', textoParcelas(p.valor, p.parcelas)),
                LinhaValor('Data', dataBR(p.data)),
              ],
            ),
          ),
          const Espaco(12),
          const Text('O valor já entrou no seu caixa automaticamente.',
              textAlign: TextAlign.center, style: TextStyle(color: Cores.textoSuave)),
        ],
      ),
      bottomNavigationBar: BarraAcao(children: [
        BotaoPrincipal('Enviar recibo por WhatsApp',
            icone: Icons.chat_outlined,
            cor: Cores.verde,
            onPressed: () => whatsapp(context, cliente.telefone, texto: _textoWhatsapp(estado, os))),
        BotaoSecundario('Voltar ao início',
            key: const Key('voltar-inicio'),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(context, Rotas.principal, (r) => false)),
      ]),
    );
  }
}

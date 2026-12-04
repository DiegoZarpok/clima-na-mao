import 'package:flutter/material.dart';

import '../modelos/modelos.dart';
import '../tema/cores.dart';
import '../util/formatos.dart';

PreferredSizeWidget barraTopo(String titulo, {String? subtitulo, List<Widget>? acoes, bool voltar = true, VoidCallback? aoVoltar}) {
  return AppBar(
    backgroundColor: Cores.primaria,
    foregroundColor: Colors.white,
    automaticallyImplyLeading: voltar,
    leading: aoVoltar == null ? null : IconButton(icon: const Icon(Icons.arrow_back), tooltip: 'Voltar', onPressed: aoVoltar),
    toolbarHeight: subtitulo == null ? 64 : 72,
    titleSpacing: (voltar || aoVoltar != null) ? 0 : 18,
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (subtitulo != null)
          Text(subtitulo, style: const TextStyle(fontSize: 13.5, color: Colors.white70, fontWeight: FontWeight.w400)),
        Text(titulo, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
      ],
    ),
    actions: acoes,
  );
}

class Conteudo extends StatelessWidget {
  const Conteudo({super.key, required this.children, this.rodape = false});
  final List<Widget> children;
  final bool rodape;

  @override
  Widget build(BuildContext context) {
    final largura = Breakpoints.larguraConteudo(MediaQuery.sizeOf(context).width);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: largura),
        child: ListView(
          padding: EdgeInsets.fromLTRB(18, 16, 18, rodape ? 24 : 32),
          children: children,
        ),
      ),
    );
  }
}

class Cartao extends StatelessWidget {
  const Cartao({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(14), this.corBorda});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color? corBorda;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Cores.cartao,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Medidas.raio),
        side: BorderSide(color: corBorda ?? Cores.borda, width: corBorda == null ? 1 : 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

class Espaco extends StatelessWidget {
  const Espaco([this.altura = 10, Key? key]) : super(key: key);
  final double altura;

  @override
  Widget build(BuildContext context) => SizedBox(height: altura);
}

class TituloSecao extends StatelessWidget {
  const TituloSecao(this.texto, {super.key, this.acao, this.onAcao});
  final String texto;
  final String? acao;
  final VoidCallback? onAcao;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              texto.toUpperCase(),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: Cores.textoSuave),
            ),
          ),
          if (acao != null)
            InkWell(
              onTap: onAcao,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text(acao!, style: const TextStyle(color: Cores.primaria, fontWeight: FontWeight.w600)),
              ),
            ),
        ],
      ),
    );
  }
}

class Indicador extends StatelessWidget {
  const Indicador({super.key, required this.valor, required this.rotulo, this.cor, this.onTap});
  final String valor;
  final String rotulo;
  final Color? cor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Cartao(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        child: Column(
          children: [
            FittedBox(
              child: Text(valor, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: cor ?? Cores.texto)),
            ),
            const SizedBox(height: 2),
            Text(rotulo, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: Cores.textoSuave)),
          ],
        ),
      ),
    );
  }
}

class Etiqueta extends StatelessWidget {
  const Etiqueta(this.texto, {super.key, this.fundo = Cores.primariaClara, this.cor = Cores.primariaEscura});
  final String texto;
  final Color fundo;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(999)),
      child: Text(texto, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: cor)),
    );
  }
}

class EtiquetaStatus extends StatelessWidget {
  const EtiquetaStatus(this.status, {super.key});
  final StatusOS status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case StatusOS.aberta:
        return Etiqueta(status.texto);
      case StatusOS.execucao:
        return Etiqueta(status.texto, fundo: Cores.amareloClaro, cor: Cores.amarelo);
      case StatusOS.receber:
        return Etiqueta(status.texto, fundo: Cores.vermelhoClaro, cor: Cores.vermelho);
      case StatusOS.paga:
        return Etiqueta(status.texto, fundo: Cores.verdeClaro, cor: Cores.verde);
    }
  }
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, this.texto, this.icone});
  final String? texto;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 21,
      backgroundColor: Cores.primariaClara,
      foregroundColor: Cores.primariaEscura,
      child: icone != null
          ? Icon(icone, size: 20)
          : Text(texto ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

class ItemLista extends StatelessWidget {
  const ItemLista({
    super.key,
    required this.titulo,
    this.linhas = const [],
    this.inicio,
    this.fim,
    this.onTap,
    this.selecionado = false,
  });
  final String titulo;
  final List<String> linhas;
  final Widget? inicio;
  final Widget? fim;
  final VoidCallback? onTap;
  final bool selecionado;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Cartao(
        onTap: onTap,
        corBorda: selecionado ? Cores.primaria : null,
        child: Row(
          children: [
            if (inicio != null) ...[inicio!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                  for (final l in linhas)
                    Text(l, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, color: Cores.textoSuave)),
                ],
              ),
            ),
            if (fim != null) ...[const SizedBox(width: 8), fim!],
          ],
        ),
      ),
    );
  }
}

class BotaoPrincipal extends StatelessWidget {
  const BotaoPrincipal(this.texto, {super.key, required this.onPressed, this.icone, this.cor = Cores.primaria});
  final String texto;
  final VoidCallback? onPressed;
  final IconData? icone;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: Medidas.alturaBotao,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: cor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Medidas.raio)),
          textStyle: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icone != null) ...[Icon(icone, size: 22), const SizedBox(width: 8)],
            Flexible(child: Text(texto, textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }
}

class BotaoSecundario extends StatelessWidget {
  const BotaoSecundario(this.texto, {super.key, required this.onPressed, this.icone, this.altura = Medidas.alturaBotao});
  final String texto;
  final VoidCallback? onPressed;
  final IconData? icone;
  final double altura;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: altura,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: Cores.primaria,
          side: const BorderSide(color: Cores.primaria, width: 1.5),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Medidas.raio)),
          textStyle: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icone != null) ...[Icon(icone, size: 20), const SizedBox(width: 6)],
            Flexible(child: Text(texto, textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }
}

class BarraAcao extends StatelessWidget {
  const BarraAcao({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final largura = Breakpoints.larguraConteudo(MediaQuery.sizeOf(context).width);
    return Container(
      color: Cores.fundo,
      child: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: largura),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) const SizedBox(height: 8),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BarraEtapas extends StatelessWidget {
  const BarraEtapas({super.key, required this.atual, required this.total});
  final int atual;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 1; i <= total; i++) ...[
          if (i > 1) const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 5,
              decoration: BoxDecoration(
                color: i <= atual ? Cores.primaria : Cores.borda,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class CaixaDica extends StatelessWidget {
  const CaixaDica(this.texto, {super.key, this.alerta = false});
  final String texto;
  final bool alerta;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: alerta ? Cores.amareloClaro : Cores.primariaClara,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(texto, style: TextStyle(fontSize: 14.5, color: alerta ? Cores.amarelo : Cores.primariaEscura)),
    );
  }
}

class EstadoVazio extends StatelessWidget {
  const EstadoVazio(this.texto, {super.key, this.icone = Icons.inbox_outlined});
  final String texto;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 10),
      child: Column(
        children: [
          Icon(icone, size: 40, color: Cores.textoSuave),
          const SizedBox(height: 8),
          Text(texto, textAlign: TextAlign.center, style: const TextStyle(color: Cores.textoSuave, fontSize: 15)),
        ],
      ),
    );
  }
}

class LinhaValor extends StatelessWidget {
  const LinhaValor(this.rotulo, this.valor, {super.key, this.total = false, this.corValor});
  final String rotulo;
  final String valor;
  final bool total;
  final Color? corValor;

  @override
  Widget build(BuildContext context) {
    final estilo = TextStyle(fontSize: total ? 19 : 15, fontWeight: total ? FontWeight.w800 : FontWeight.w400);
    return Container(
      padding: EdgeInsets.only(top: total ? 12 : 8, bottom: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: total ? Cores.texto : Cores.borda, width: total ? 2 : 1)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(rotulo, style: estilo)),
          Text(valor, style: estilo.copyWith(color: corValor)),
        ],
      ),
    );
  }
}

class ResumoValores extends StatelessWidget {
  const ResumoValores({super.key, required this.maoDeObra, required this.materiais});
  final double maoDeObra;
  final List<ItemMaterial> materiais;

  @override
  Widget build(BuildContext context) {
    final total = maoDeObra + materiais.fold<double>(0, (s, m) => s + m.subtotal);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [const Expanded(child: Text('Mão de obra')), Text(dinheiro(maoDeObra))]),
        ),
        for (final m in materiais) LinhaValor('${m.nome} x ${m.qtd}', dinheiro(m.subtotal)),
        LinhaValor('Total', dinheiro(total), total: true),
      ],
    );
  }
}

class Escolhas extends StatelessWidget {
  const Escolhas({super.key, required this.opcoes, required this.selecionadas, required this.onTap, this.rotulos});
  final List<String> opcoes;
  final Set<String> selecionadas;
  final ValueChanged<String> onTap;
  final Map<String, String>? rotulos;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in opcoes)
          ChoiceChip(
            label: Text(rotulos?[o] ?? o),
            selected: selecionadas.contains(o),
            showCheckmark: false,
            onSelected: (_) => onTap(o),
            selectedColor: Cores.primaria,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: selecionadas.contains(o) ? Colors.white : Cores.texto,
              fontWeight: selecionadas.contains(o) ? FontWeight.w600 : FontWeight.w400,
              fontSize: 15,
            ),
            side: BorderSide(color: selecionadas.contains(o) ? Cores.primaria : Cores.borda, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          ),
      ],
    );
  }
}

class Rotulo extends StatelessWidget {
  const Rotulo(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        texto.toUpperCase(),
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.6, color: Cores.textoSuave),
      ),
    );
  }
}

class MensagemErro extends StatelessWidget {
  const MensagemErro(this.texto, {super.key});
  final String? texto;

  @override
  Widget build(BuildContext context) {
    if (texto == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(texto!, style: const TextStyle(color: Cores.vermelho, fontSize: 14)),
    );
  }
}

InputDecoration decoracaoCampo(String rotulo, {String? dica, String? erro, Widget? sufixo}) {
  OutlineInputBorder borda(Color cor, [double largura = 1.5]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: cor, width: largura),
      );
  return InputDecoration(
    labelText: rotulo,
    hintText: dica,
    errorText: erro,
    errorMaxLines: 2,
    filled: true,
    fillColor: Colors.white,
    suffixIcon: sufixo,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: borda(Cores.borda),
    enabledBorder: borda(Cores.borda),
    focusedBorder: borda(Cores.primaria, 2),
    errorBorder: borda(Cores.vermelho),
    focusedErrorBorder: borda(Cores.vermelho, 2),
  );
}

void avisar(BuildContext context, String texto) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(texto, style: const TextStyle(fontWeight: FontWeight.w600)),
    behavior: SnackBarBehavior.floating,
    backgroundColor: Cores.azulNoite,
    duration: const Duration(seconds: 3),
  ));
}

Future<bool> confirmar(BuildContext context, String titulo, String texto, String rotulo) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: Text(texto),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Voltar')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Cores.primaria),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(rotulo),
        ),
      ],
    ),
  );
  return r ?? false;
}

Future<T?> abrirFolha<T>(BuildContext context, Widget Function(BuildContext) construtor) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Cores.fundo,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
        child: construtor(ctx),
      ),
    ),
  );
}

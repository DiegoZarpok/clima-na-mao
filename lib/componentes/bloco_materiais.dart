import 'package:flutter/material.dart';

import '../modelos/modelos.dart';
import '../tema/cores.dart';
import '../util/formatos.dart';
import 'componentes.dart';

class BlocoMateriais extends StatelessWidget {
  const BlocoMateriais({super.key, required this.titulo, required this.lista, required this.catalogo, required this.aoMudar});
  final String titulo;
  final List<ItemMaterial> lista;
  final List<ItemMaterial> catalogo;
  final VoidCallback aoMudar;

  void _adicionar(BuildContext context, String nome, double preco) {
    final existente = lista.where((m) => m.nome == nome);
    if (existente.isNotEmpty) {
      existente.first.qtd++;
    } else {
      lista.add(ItemMaterial(nome: nome, preco: preco));
    }
    aoMudar();
    avisar(context, '$nome adicionado');
  }

  Future<void> _outro(BuildContext context) async {
    final nome = TextEditingController();
    final preco = TextEditingController();
    String? erroNome;
    String? erroPreco;
    await abrirFolha<void>(context, (ctx) {
      return StatefulBuilder(builder: (ctx, setFolha) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Outro material', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
            const Espaco(14),
            TextField(key: const Key('material-nome'), controller: nome, decoration: decoracaoCampo('Nome', dica: 'Ex.: Fita PVC', erro: erroNome)),
            const Espaco(12),
            TextField(
              key: const Key('material-preco'),
              controller: preco,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: decoracaoCampo('Preço (R\$)', dica: '0,00', erro: erroPreco),
            ),
            const Espaco(16),
            BotaoPrincipal('Adicionar', onPressed: () {
              final valor = lerValor(preco.text);
              setFolha(() {
                erroNome = nome.text.trim().isEmpty ? 'Informe o nome.' : null;
                erroPreco = valor > 0 ? null : 'Informe um preço maior que zero.';
              });
              if (erroNome != null || erroPreco != null) return;
              Navigator.pop(ctx);
              _adicionar(context, nome.text.trim(), valor);
            }),
          ],
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloSecao(titulo),
        Cartao(
          child: lista.isEmpty
              ? const Text('Nenhum material. Toque abaixo para adicionar.', style: TextStyle(color: Cores.textoSuave))
              : Column(
                  children: [
                    for (var i = 0; i < lista.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(lista[i].nome, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  Text('${dinheiro(lista[i].preco)} cada', style: const TextStyle(fontSize: 13.5, color: Cores.textoSuave)),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Diminuir',
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () {
                                if (lista[i].qtd > 1) lista[i].qtd--;
                                aoMudar();
                              },
                            ),
                            Text('${lista[i].qtd}', style: const TextStyle(fontWeight: FontWeight.w700)),
                            IconButton(
                              tooltip: 'Aumentar',
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () {
                                lista[i].qtd++;
                                aoMudar();
                              },
                            ),
                            IconButton(
                              tooltip: 'Remover',
                              icon: const Icon(Icons.close, color: Cores.vermelho),
                              onPressed: () {
                                final nomeRemovido = lista[i].nome;
                                lista.removeAt(i);
                                aoMudar();
                                avisar(context, '$nomeRemovido removido');
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        const Espaco(12),
        const Rotulo('Adicionar rápido'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in catalogo)
              ActionChip(
                key: Key('add-${m.nome}'),
                label: Text('+ ${m.nome}'),
                backgroundColor: Colors.white,
                side: const BorderSide(color: Cores.borda, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                onPressed: () => _adicionar(context, m.nome, m.preco),
              ),
            ActionChip(
              key: const Key('add-outro'),
              label: const Text('+ Outro...'),
              backgroundColor: Colors.white,
              side: const BorderSide(color: Cores.borda, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
              onPressed: () => _outro(context),
            ),
          ],
        ),
      ],
    );
  }
}

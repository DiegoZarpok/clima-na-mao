import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../componentes/bloco_materiais.dart';
import '../componentes/componentes.dart';
import '../estado/app_estado.dart';
import '../modelos/modelos.dart';
import '../rotas.dart';
import '../tema/cores.dart';
import '../util/formatos.dart';
import '../util/regras.dart';
import 'os_detalhe.dart';

class TelaExecucao extends StatefulWidget {
  const TelaExecucao({super.key, required this.osId});
  final int osId;

  @override
  State<TelaExecucao> createState() => _TelaExecucaoState();
}

class _TelaExecucaoState extends State<TelaExecucao> {
  late final TextEditingController _mao;
  late final TextEditingController _obs;

  @override
  void initState() {
    super.initState();
    final os = EstadoProvider.ler(context).ordem(widget.osId);
    _mao = TextEditingController(text: os == null ? '' : valorParaCampo(os.maoDeObra));
    _obs = TextEditingController(text: os?.observacao ?? '');
  }

  @override
  void dispose() {
    _mao.dispose();
    _obs.dispose();
    super.dispose();
  }

  Future<void> _adicionarFoto(OrdemServico os) async {
    try {
      final arquivo = await ImagePicker().pickImage(source: kIsWeb ? ImageSource.gallery : ImageSource.camera, maxWidth: 1280);
      if (arquivo == null) return;
      final bytes = await arquivo.readAsBytes();
      os.fotos.add(Foto(rotulo: 'Foto ${os.fotos.length + 1}', bytes: bytes));
      if (!mounted) return;
      EstadoProvider.ler(context).atualizar();
      avisar(context, 'Foto adicionada à OS #${os.id}');
    } catch (_) {
      if (mounted) avisar(context, 'Não foi possível abrir a câmera ou as fotos.');
    }
  }

  Future<void> _concluir(OrdemServico os) async {
    final estado = EstadoProvider.ler(context);
    final faltam = (checklists[os.tipo] ?? []).length - os.checklist.length;
    if (faltam > 0) {
      final ok = await confirmar(context, 'Concluir mesmo assim?', 'Ainda há $faltam item(ns) do checklist sem marcar.', 'Concluir');
      if (!ok || !mounted) return;
    }
    estado.concluirServico(os);
    Navigator.pushReplacementNamed(context, Rotas.pagamento, arguments: os.id);
    avisar(context, 'Serviço concluído. Agora registre o pagamento.');
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoProvider.of(context);
    final os = estado.ordem(widget.osId);
    if (os == null) return const TelaNaoEncontrada();
    if (os.status != StatusOS.execucao) return TelaOS(osId: os.id);
    final itens = checklists[os.tipo] ?? [];
    final equipamento = estado.equipamento(os.equipamentoId);
    return Scaffold(
      appBar: barraTopo('Execução do serviço', subtitulo: 'OS #${os.id} · ${equipamento.nome}'),
      body: Conteudo(
        rodape: true,
        children: [
          const CaixaDica('Tudo o que você marcar aqui é salvo na hora. Pode sair e voltar depois.'),
          TituloSecao('Checklist · ${os.tipo}  ${os.checklist.length}/${itens.length}'),
          Cartao(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Column(
              children: [
                for (var i = 0; i < itens.length; i++)
                  CheckboxListTile(
                    key: Key('check-$i'),
                    value: os.checklist.contains(i),
                    activeColor: Cores.primaria,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(itens[i]),
                    onChanged: (v) {
                      v == true ? os.checklist.add(i) : os.checklist.remove(i);
                      estado.atualizar();
                    },
                  ),
              ],
            ),
          ),
          const TituloSecao('Fotos'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in os.fotos)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 96,
                    height: 96,
                    color: Cores.primariaClara,
                    alignment: Alignment.bottomLeft,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (f.bytes != null) Image.memory(f.bytes!, fit: BoxFit.cover),
                        Align(
                          alignment: Alignment.bottomLeft,
                          child: Container(
                            margin: const EdgeInsets.all(5),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(6)),
                            child: Text(f.rotulo, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              InkWell(
                key: const Key('adicionar-foto'),
                onTap: () => _adicionarFoto(os),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Cores.borda, width: 2),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.photo_camera_outlined, color: Cores.primaria, size: 28),
                      Text('Adicionar', style: TextStyle(color: Cores.primaria, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          BlocoMateriais(titulo: 'Materiais usados', lista: os.materiais, catalogo: estado.catalogo, aoMudar: estado.atualizar),
          const Espaco(14),
          TextField(
            controller: _mao,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: decoracaoCampo('Mão de obra (R\$)'),
            onChanged: (t) {
              os.maoDeObra = lerValor(t);
              estado.atualizar();
            },
          ),
          const Espaco(14),
          TextField(
            controller: _obs,
            maxLines: 3,
            decoration: decoracaoCampo('Observação técnica', dica: 'Ex.: pressão normalizada, dreno desobstruído'),
            onChanged: (t) => os.observacao = t,
          ),
          const Espaco(14),
          Cartao(
            child: Row(
              children: [
                const Expanded(child: Text('Total do serviço', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                Text(dinheiro(os.total), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BarraAcao(children: [
        BotaoPrincipal('Concluir serviço', key: const Key('concluir-servico'), icone: Icons.check, onPressed: () => _concluir(os)),
      ]),
    );
  }
}

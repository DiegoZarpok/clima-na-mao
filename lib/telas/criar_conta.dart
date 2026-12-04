import 'package:flutter/material.dart';

import '../componentes/componentes.dart';
import '../estado/app_estado.dart';
import '../modelos/modelos.dart';
import '../rotas.dart';
import '../tema/cores.dart';
import '../util/formatos.dart';
import '../util/regras.dart';

class TelaCriarConta extends StatefulWidget {
  const TelaCriarConta({super.key});

  @override
  State<TelaCriarConta> createState() => _TelaCriarContaState();
}

class _TelaCriarContaState extends State<TelaCriarConta> {
  int _etapa = 1;
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _telefone = TextEditingController();
  final _empresa = TextEditingController();
  final _pix = TextEditingController();
  final _senha = TextEditingController();
  final _confirma = TextEditingController();
  bool _termos = false;
  bool _ocultar = true;
  final Map<String, String?> _erros = {};

  static const _nomesEtapas = ['Seus dados', 'Sua empresa', 'Crie sua senha'];

  @override
  void dispose() {
    for (final c in [_nome, _email, _telefone, _empresa, _pix, _senha, _confirma]) {
      c.dispose();
    }
    super.dispose();
  }

  void _voltar() {
    if (_etapa > 1) {
      setState(() => _etapa--);
    } else {
      Navigator.pop(context);
    }
  }

  void _continuar() {
    final estado = EstadoProvider.ler(context);
    setState(() {
      _erros.clear();
      if (_etapa == 1) {
        if (_nome.text.trim().isEmpty) _erros['nome'] = 'Informe seu nome.';
        if (!emailValido(_email.text)) {
          _erros['email'] = 'Informe um e-mail válido.';
        } else if (estado.emailJaCadastrado(_email.text)) {
          _erros['email'] = 'Já existe uma conta com este e-mail. Volte e toque em Entrar.';
        }
        if (soNumeros(_telefone.text).length < 10) _erros['telefone'] = 'Telefone com DDD (10 ou 11 números).';
      }
      if (_etapa == 2 && _empresa.text.trim().isEmpty) _erros['empresa'] = 'Informe o nome da empresa.';
      if (_erros.isEmpty) _etapa++;
    });
    if (_erros.isNotEmpty) avisar(context, 'Complete os campos destacados');
  }

  void _criar() {
    setState(() {
      _erros.clear();
      if (!senhaValida(_senha.text)) _erros['senha'] = 'A senha precisa ter pelo menos 6 caracteres e um número.';
      if (_erros['senha'] == null && _senha.text != _confirma.text) _erros['confirma'] = 'As senhas não são iguais.';
      if (!_termos) _erros['termos'] = 'Para criar a conta, aceite os termos.';
    });
    if (_erros.isNotEmpty) {
      avisar(context, 'Confira os campos destacados');
      return;
    }
    final telefone = soNumeros(_telefone.text);
    final usuario = EstadoProvider.ler(context).criarConta(
      nome: _nome.text,
      email: _email.text,
      telefone: telefone,
      empresa: _empresa.text,
      chavePix: _pix.text.trim().isEmpty ? telefoneBR(telefone) : _pix.text,
      senha: _senha.text,
    );
    Navigator.pushReplacementNamed(context, Rotas.contaCriada, arguments: usuario);
  }

  Widget _barraForca() {
    final nivel = _senha.text.isEmpty ? 0 : forcaSenha(_senha.text);
    const cores = [Cores.vermelho, Cores.amarelo, Cores.verde];
    const textos = ['Senha fraca', 'Senha média', 'Senha forte'];
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          for (var i = 1; i <= 3; i++)
            Container(
              width: 34,
              height: 5,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                color: nivel >= i ? cores[nivel - 1] : Cores.borda,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          const SizedBox(width: 8),
          Text(nivel == 0 ? 'Use letras e números' : textos[nivel - 1],
              key: const Key('forca-texto'), style: const TextStyle(fontSize: 13.5, color: Cores.textoSuave)),
        ],
      ),
    );
  }

  List<Widget> _campos() {
    switch (_etapa) {
      case 1:
        return [
          const CaixaDica('Leva menos de um minuto. Esses dados aparecem no recibo enviado aos seus clientes.'),
          TextField(
            key: const Key('conta-nome'),
            controller: _nome,
            textCapitalization: TextCapitalization.words,
            decoration: decoracaoCampo('Seu nome *', dica: 'Ex.: Pedro Costa', erro: _erros['nome']),
          ),
          const Espaco(14),
          TextField(
            key: const Key('conta-email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: decoracaoCampo('E-mail *', dica: 'seu@email.com', erro: _erros['email']),
          ),
          const Espaco(14),
          TextField(
            key: const Key('conta-telefone'),
            controller: _telefone,
            keyboardType: TextInputType.phone,
            inputFormatters: [MascaraTelefone()],
            decoration: decoracaoCampo('Telefone / WhatsApp *', dica: '(73) 99999-9999', erro: _erros['telefone']),
          ),
        ];
      case 2:
        return [
          const CaixaDica('O nome da empresa aparece no recibo. A chave Pix aparece na tela de pagamento para o cliente pagar.'),
          TextField(
            key: const Key('conta-empresa'),
            controller: _empresa,
            decoration: decoracaoCampo('Nome da empresa *', dica: 'Ex.: Pedro Refrigeração', erro: _erros['empresa']),
          ),
          const Espaco(14),
          TextField(
            key: const Key('conta-pix'),
            controller: _pix,
            decoration: decoracaoCampo('Chave Pix (opcional)', dica: 'CPF, e-mail, telefone ou chave aleatória'),
          ),
        ];
      default:
        return [
          TextField(
            key: const Key('conta-senha'),
            controller: _senha,
            obscureText: _ocultar,
            onChanged: (_) => setState(() => _erros.remove('senha')),
            decoration: decoracaoCampo(
              'Senha *',
              dica: 'Mínimo 6 caracteres, com número',
              erro: _erros['senha'],
              sufixo: TextButton(
                onPressed: () => setState(() => _ocultar = !_ocultar),
                child: Text(_ocultar ? 'Mostrar' : 'Ocultar'),
              ),
            ),
          ),
          _barraForca(),
          const Espaco(14),
          TextField(
            key: const Key('conta-confirma'),
            controller: _confirma,
            obscureText: true,
            decoration: decoracaoCampo('Confirme a senha *', dica: 'Digite a senha de novo', erro: _erros['confirma']),
          ),
          const Espaco(8),
          CheckboxListTile(
            key: const Key('conta-termos'),
            value: _termos,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: Cores.primaria,
            onChanged: (v) => setState(() {
              _termos = v ?? false;
              _erros.remove('termos');
            }),
            title: const Text('Li e aceito os termos de uso e a política de privacidade (dados dos clientes tratados conforme a LGPD).',
                style: TextStyle(fontSize: 14.5)),
          ),
          MensagemErro(_erros['termos']),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: barraTopo('Criar conta', subtitulo: 'Etapa $_etapa de 3 · ${_nomesEtapas[_etapa - 1]}', aoVoltar: _voltar),
      body: Column(
        children: [
          Expanded(
            child: Conteudo(
              rodape: true,
              children: [
                BarraEtapas(atual: _etapa, total: 3),
                const Espaco(12),
                ..._campos(),
              ],
            ),
          ),
          BarraAcao(children: [
            _etapa < 3
                ? BotaoPrincipal('Continuar', key: const Key('conta-continuar'), onPressed: _continuar)
                : BotaoPrincipal('Criar conta', key: const Key('conta-criar'), icone: Icons.check, onPressed: _criar),
          ]),
        ],
      ),
    );
  }
}

class TelaContaCriada extends StatelessWidget {
  const TelaContaCriada({super.key, required this.usuario});
  final Usuario usuario;

  @override
  Widget build(BuildContext context) {
    final u = usuario;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Conteudo(
              rodape: true,
              children: [
                const Espaco(40),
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
                      const Text('Conta criada!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      const Text('Agora é só entrar com seu e-mail e senha.', style: TextStyle(color: Cores.textoSuave)),
                      const Espaco(14),
                      LinhaValor('Nome', u.tecnico.nome),
                      LinhaValor('Empresa', u.tecnico.empresa),
                      LinhaValor('E-mail', u.email),
                      LinhaValor('Telefone', telefoneBR(u.tecnico.telefone)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          BarraAcao(children: [
            BotaoPrincipal('Ir para o login', key: const Key('ir-login'), onPressed: () {
              Navigator.pushNamedAndRemoveUntil(context, Rotas.entrar, (r) => false, arguments: u.email);
              avisar(context, 'Conta criada. Digite sua senha para entrar.');
            }),
          ]),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../componentes/componentes.dart';
import '../estado/app_estado.dart';
import '../rotas.dart';
import '../tema/cores.dart';
import '../util/regras.dart';

class TelaEntrar extends StatefulWidget {
  const TelaEntrar({super.key, this.emailInicial});
  final String? emailInicial;

  @override
  State<TelaEntrar> createState() => _TelaEntrarState();
}

class _TelaEntrarState extends State<TelaEntrar> {
  late final TextEditingController _email = TextEditingController(text: widget.emailInicial ?? '');
  final _senha = TextEditingController();
  bool _ocultar = true;
  String? _erroEmail;
  String? _erroSenha;
  String? _erroLogin;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _entrar() {
    setState(() {
      _erroEmail = emailValido(_email.text) ? null : 'Informe um e-mail válido.';
      _erroSenha = _senha.text.isEmpty ? 'Informe sua senha.' : null;
      _erroLogin = null;
    });
    if (_erroEmail != null || _erroSenha != null) return;
    final estado = EstadoProvider.ler(context);
    final erro = estado.entrar(_email.text, _senha.text);
    if (erro != null) {
      setState(() => _erroLogin = erro);
      _senha.clear();
      return;
    }
    Navigator.pushNamedAndRemoveUntil(context, Rotas.principal, (r) => false);
    avisar(context, 'Bem-vindo, ${estado.tecnico.nome}!');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 56, 18, 34),
              decoration: const BoxDecoration(
                color: Cores.primaria,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(22)),
                    child: const Icon(Icons.ac_unit, color: Colors.white, size: 40),
                  ),
                  const Espaco(14),
                  const Text('Clima na Mão', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
                  const Espaco(4),
                  const Text('Seu atendimento na palma da mão', style: TextStyle(color: Colors.white70, fontSize: 15)),
                ],
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Entrar', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                      const Espaco(16),
                      TextField(
                        key: const Key('login-email'),
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.username],
                        decoration: decoracaoCampo('E-mail', dica: 'seu@email.com', erro: _erroEmail),
                        onSubmitted: (_) => _entrar(),
                      ),
                      const Espaco(14),
                      TextField(
                        key: const Key('login-senha'),
                        controller: _senha,
                        obscureText: _ocultar,
                        autofillHints: const [AutofillHints.password],
                        decoration: decoracaoCampo(
                          'Senha',
                          dica: 'Sua senha',
                          erro: _erroSenha,
                          sufixo: TextButton(
                            onPressed: () => setState(() => _ocultar = !_ocultar),
                            child: Text(_ocultar ? 'Mostrar' : 'Ocultar'),
                          ),
                        ),
                        onSubmitted: (_) => _entrar(),
                      ),
                      if (_erroLogin != null) ...[const Espaco(14), CaixaDica(_erroLogin!, alerta: true)],
                      const Espaco(16),
                      BotaoPrincipal('Entrar', key: const Key('botao-entrar'), onPressed: _entrar),
                      const Espaco(16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('Ainda não tem conta?'),
                          TextButton(
                            key: const Key('link-criar-conta'),
                            onPressed: () => Navigator.pushNamed(context, Rotas.criarConta),
                            child: const Text('Criar conta', style: TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
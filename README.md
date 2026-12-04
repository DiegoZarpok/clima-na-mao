# Clima na Mão

Aplicativo para técnicos de climatização organizarem clientes, equipamentos, ordens de serviço, pagamentos e caixa. Projeto da disciplina SIS926 UX Design e Prototipação de Interfaces (Unex Itabuna, 2026), desenvolvido em Flutter/Dart a partir do protótipo validado pelo grupo.

## Equipe e telas

| Subgrupo | Integrante | Telas |
|---|---|---|
| Core & Onboarding | Yago Pereira Carvalho | Entrar |
| Core & Onboarding | Camila Fernanda dos Santos | Criar conta, Conta criada |
| Core & Onboarding | Ângelo de Carvalho | Início |
| Core & Onboarding | Ricardo Lemos | Clientes, Cliente |
| Módulo Transacional | Júlio César Aragão Santana | Nova OS |
| Módulo Transacional | Pedro Almeida Carvalho | Detalhe da OS, Execução |
| Módulo Transacional | Diego Ailton Silva Barbosa | Pagamento |
| Relatórios, Histórico & Handoff | Pedro Henrique Costa | Histórico do equipamento, Ordens |
| Relatórios, Histórico & Handoff | Tiago Augusto Rocha Oliveira | Recibo |
| Relatórios, Histórico & Handoff | Alexandre Pereira Muniz | Caixa |

## Como rodar

Requisitos: Git, Flutter 3.x (testado no 3.50.1 com Dart 3.14) e um navegador (Edge ou Chrome).

```
git clone https://github.com/DiegoZarpok/clima-na-mao.git
cd clima-na-mao
flutter pub get
flutter run -d edge
```

Com o Chrome instalado, use `flutter run -d chrome`.

Conta de demonstração: `diego@climanamao.com`, senha `123456`. Também é possível criar uma conta nova pela tela Criar conta.

Para rodar os testes automáticos:

```
flutter test
```

## Estrutura

```
lib/
  main.dart                 app, tema e idioma pt-BR
  rotas.dart                rotas nomeadas e proteção de login
  tema/                     cores, medidas, breakpoints e tema
  componentes/              componentes reutilizáveis (botões, cartões, listas, etiquetas)
  modelos/                  Cliente, Equipamento, OrdemServico, Pagamento, Lancamento
  dados/                    dados de exemplo carregados na memória
  estado/                   AppEstado (ChangeNotifier) e EstadoProvider
  util/                     formatação (dinheiro, datas, telefone) e regras de negócio
  telas/                    as 14 telas do app
test/
  widget_test.dart          testes das regras e do login
```

## Regras de negócio

- Atendimento de segunda a sexta das 07:00 às 19:00 e sábado das 07:00 às 12:00. Domingo fechado.
- Não é possível agendar em data passada. Horários de 30 em 30 minutos; no dia atual só aparecem horários futuros.
- Cartão de crédito sem juros: acima de R$ 800,00 até 10x; até R$ 500,00 até 6x; demais valores até 5x.
- Senha com no mínimo 6 caracteres e pelo menos um número. Telefone com 10 ou 11 dígitos.
- Ao registrar um pagamento, o valor entra automaticamente no caixa.

## Responsividade

- Telas com menos de 900 px de largura: menu inferior com o botão Nova OS no centro.
- Telas com 900 px ou mais: menu lateral (NavigationRail) com botão de nova OS.
- O conteúdo fica centralizado com largura máxima para leitura confortável em telas grandes.

## Limitações conhecidas

- Não há banco de dados nem servidor: os dados ficam na memória e voltam ao exemplo inicial quando o app é recarregado.
- Contas criadas no app compartilham os mesmos dados de exemplo.
- Os botões Ligar e WhatsApp abrem o aplicativo do sistema; no navegador abrem o WhatsApp Web.
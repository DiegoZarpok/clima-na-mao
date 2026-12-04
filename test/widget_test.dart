import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:clima_na_mao/estado/app_estado.dart';
import 'package:clima_na_mao/main.dart';
import 'package:clima_na_mao/util/formatos.dart';
import 'package:clima_na_mao/util/regras.dart';

void main() {
  group('Regras de negócio', () {
    test('formata dinheiro no padrão brasileiro', () {
      expect(dinheiro(1150), 'R\$ 1.150,00');
      expect(dinheiro(89.9), 'R\$ 89,90');
    });

    test('parcelamento segue a faixa de valor', () {
      expect(maxParcelas(1200), 10);
      expect(maxParcelas(800), 5);
      expect(maxParcelas(650), 5);
      expect(maxParcelas(500), 6);
      expect(maxParcelas(180), 6);
    });

    test('domingo não tem horário e sábado fecha às 12h', () {
      final domingo = DateTime(2026, 12, 6);
      final sabado = DateTime(2026, 12, 5);
      final antes = DateTime(2026, 12, 1, 6);
      expect(horariosDisponiveis(domingo, agora: antes), isEmpty);
      final horasSabado = horariosDisponiveis(sabado, agora: antes);
      expect(horasSabado.first, '07:00');
      expect(horasSabado.last, '12:00');
    });

    test('dia útil vai das 07:00 às 19:00', () {
      final segunda = DateTime(2026, 12, 7);
      final horas = horariosDisponiveis(segunda, agora: DateTime(2026, 12, 1));
      expect(horas.first, '07:00');
      expect(horas.last, '19:00');
    });

    test('hoje só mostra horários futuros', () {
      final agora = DateTime(2026, 12, 7, 15, 10);
      final horas = horariosDisponiveis(agora, agora: agora);
      expect(horas.first, '15:30');
    });

    test('valida e-mail e senha', () {
      expect(emailValido('diego@climanamao.com'), isTrue);
      expect(emailValido('diego@'), isFalse);
      expect(senhaValida('123456'), isTrue);
      expect(senhaValida('abcdef'), isFalse);
      expect(senhaValida('a1'), isFalse);
    });
  });

  group('Login', () {
    Future<void> abrirApp(WidgetTester tester, AppEstado estado) async {
      tester.view.physicalSize = const Size(1280, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ClimaNaMaoApp(estado: estado));
      await tester.pumpAndSettle();
    }

    Future<void> esperarAvisos(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }

    testWidgets('senha errada mostra aviso e não entra', (tester) async {
      final estado = AppEstado();
      await abrirApp(tester, estado);
      await tester.enterText(find.byKey(const Key('login-email')), 'diego@climanamao.com');
      await tester.enterText(find.byKey(const Key('login-senha')), '000000');
      await tester.ensureVisible(find.byKey(const Key('botao-entrar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('botao-entrar')));
      await tester.pumpAndSettle();
      expect(estado.logado, isFalse);
      expect(find.byKey(const Key('botao-entrar')), findsOneWidget);
      await esperarAvisos(tester);
    });

    testWidgets('conta de demonstração entra no app', (tester) async {
      final estado = AppEstado();
      await abrirApp(tester, estado);
      await tester.enterText(find.byKey(const Key('login-email')), 'diego@climanamao.com');
      await tester.enterText(find.byKey(const Key('login-senha')), '123456');
      await tester.ensureVisible(find.byKey(const Key('botao-entrar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('botao-entrar')));
      await tester.pumpAndSettle();
      expect(estado.logado, isTrue);
      expect(find.byKey(const Key('botao-entrar')), findsNothing);
      await esperarAvisos(tester);
    });
  });
}
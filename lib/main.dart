import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'estado/app_estado.dart';
import 'rotas.dart';
import 'tema/tema.dart';

void main() {
  runApp(ClimaNaMaoApp(estado: AppEstado()));
}

class ClimaNaMaoApp extends StatelessWidget {
  const ClimaNaMaoApp({super.key, required this.estado});
  final AppEstado estado;

  @override
  Widget build(BuildContext context) {
    return EstadoProvider(
      estado: estado,
      child: MaterialApp(
        title: 'Clima na Mão',
        debugShowCheckedModeBanner: false,
        theme: temaClimaNaMao(),
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        initialRoute: Rotas.entrar,
        onGenerateRoute: Rotas.gerar,
      ),
    );
  }
}

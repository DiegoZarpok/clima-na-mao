import 'package:flutter/material.dart';

import 'cores.dart';

ThemeData temaClimaNaMao() {
  final esquema = ColorScheme.fromSeed(
    seedColor: Cores.primaria,
    primary: Cores.primaria,
    surface: Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: Cores.fundo,
    fontFamily: 'Roboto',
  );
}

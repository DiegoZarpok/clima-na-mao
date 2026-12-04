import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'componentes.dart';

Future<void> abrirLink(BuildContext context, String endereco) async {
  final ok = await launchUrl(Uri.parse(endereco), mode: LaunchMode.externalApplication).catchError((_) => false);
  if (!ok && context.mounted) avisar(context, 'Não foi possível abrir: $endereco');
}

Future<void> ligar(BuildContext context, String telefone) => abrirLink(context, 'tel:+55$telefone');

Future<void> whatsapp(BuildContext context, String telefone, {String? texto}) {
  final base = 'https://wa.me/55$telefone';
  return abrirLink(context, texto == null ? base : '$base?text=${Uri.encodeComponent(texto)}');
}

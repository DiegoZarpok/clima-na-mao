import 'package:flutter/material.dart';

import '../modelos/modelos.dart';
import '../rotas.dart';
import '../tema/cores.dart';
import 'aba_caixa.dart';
import 'aba_clientes.dart';
import 'aba_inicio.dart';
import 'aba_ordens.dart';

class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  int _aba = 0;
  StatusOS? _filtroOrdens;

  void _irPara(int aba, {StatusOS? filtro}) {
    setState(() {
      _aba = aba;
      if (aba == 2) _filtroOrdens = filtro;
    });
  }

  void _novaOS() => Navigator.pushNamed(context, Rotas.novaOS);

  Widget _corpo() {
    switch (_aba) {
      case 1:
        return const AbaClientes();
      case 2:
        return AbaOrdens(filtro: _filtroOrdens, aoMudarFiltro: (f) => setState(() => _filtroOrdens = f));
      case 3:
        return const AbaCaixa();
      default:
        return AbaInicio(aoIrPara: _irPara);
    }
  }

  @override
  Widget build(BuildContext context) {
    final largo = MediaQuery.sizeOf(context).width >= Breakpoints.expandido;
    if (largo) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _aba,
              onDestinationSelected: (i) => _irPara(i),
              labelType: NavigationRailLabelType.all,
              backgroundColor: Colors.white,
              indicatorColor: Cores.primariaClara,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: FloatingActionButton(
                  heroTag: 'nova-os-rail',
                  tooltip: 'Nova ordem de serviço',
                  backgroundColor: Cores.primaria,
                  foregroundColor: Colors.white,
                  onPressed: _novaOS,
                  child: const Icon(Icons.add),
                ),
              ),
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: Text('Início')),
                NavigationRailDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: Text('Clientes')),
                NavigationRailDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: Text('Ordens')),
                NavigationRailDestination(icon: Icon(Icons.attach_money), label: Text('Caixa')),
              ],
            ),
            const VerticalDivider(width: 1, color: Cores.borda),
            Expanded(child: _corpo()),
          ],
        ),
      );
    }
    final indiceBarra = _aba >= 2 ? _aba + 1 : _aba;
    return Scaffold(
      body: _corpo(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: indiceBarra,
        backgroundColor: Colors.white,
        indicatorColor: Cores.primariaClara,
        onDestinationSelected: (i) {
          if (i == 2) {
            _novaOS();
          } else {
            _irPara(i > 2 ? i - 1 : i);
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Início'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Clientes'),
          NavigationDestination(
            key: Key('menu-nova-os'),
            icon: CircleAvatar(
              radius: 22,
              backgroundColor: Cores.primaria,
              foregroundColor: Colors.white,
              child: Icon(Icons.add),
            ),
            label: 'Nova OS',
          ),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: 'Ordens'),
          NavigationDestination(icon: Icon(Icons.attach_money), label: 'Caixa'),
        ],
      ),
    );
  }
}

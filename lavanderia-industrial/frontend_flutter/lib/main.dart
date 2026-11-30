import 'package:flutter/material.dart';
import 'features/catalogo/catalogo_screen.dart';
import 'features/recomendador/recomendador_screen.dart';
import 'features/seguimiento/seguimiento_screen.dart';
import 'features/asistente/asistente_screen.dart';
import 'features/configuracion/config_dialog.dart';

void main() {
  runApp(const LavanderiaApp());
}

class LavanderiaApp extends StatelessWidget {
  const LavanderiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lavandería Industrial Smart',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const HomeNavigation(),
    );
  }
}

class HomeNavigation extends StatefulWidget {
  const HomeNavigation({super.key});

  @override
  State<HomeNavigation> createState() => _HomeNavigationState();
}

class _HomeNavigationState extends State<HomeNavigation> {
  int _indiceActual = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pantallas = [
      const CatalogoScreen(),
      const RecomendadorScreen(),
      const SeguimientoScreen(),
      AsistenteScreen(
        onIrARecomendador: () => setState(() => _indiceActual = 1),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lavandería Industrial'),
        actions: [
          IconButton(
            tooltip: 'Configurar URL del servidor',
            icon: const Icon(Icons.settings),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => const ConfigUrlDialog(),
              );
            },
          ),
        ],
      ),
      body: pantallas[_indiceActual],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceActual,
        onDestinationSelected: (idx) => setState(() => _indiceActual = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.local_laundry_service), label: 'Catálogo'),
          NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'Recomendar'),
          NavigationDestination(icon: Icon(Icons.qr_code_scanner), label: 'Folios'),
          NavigationDestination(icon: Icon(Icons.smart_toy), label: 'Asistente'),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'core/api/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/admin/admin_auditoria_screen.dart';
import 'features/admin/admin_catalogo_screen.dart';
import 'features/admin/admin_dashboard_screen.dart';
import 'features/admin/admin_usuarios_screen.dart';
import 'features/asistente/asistente_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/catalogo/catalogo_screen.dart';
import 'features/cliente/cliente_inicio_screen.dart';
import 'features/configuracion/config_dialog.dart';
import 'features/operador/operador_planta_screen.dart';
import 'features/recomendador/recomendador_screen.dart';
import 'features/seguimiento/seguimiento_screen.dart';

void main() {
  runApp(const LavanderiaApp());
}

class LavanderiaApp extends StatefulWidget {
  const LavanderiaApp({super.key});

  @override
  State<LavanderiaApp> createState() => _LavanderiaAppState();
}

class _LavanderiaAppState extends State<LavanderiaApp> {
  Map<String, dynamic>? _usuario;
  bool _cargandoSesion = true;

  @override
  void initState() {
    super.initState();
    _restaurarSesion();
  }

  Future<void> _restaurarSesion() async {
    final token = await ApiClient.getToken();
    if (token == null || token.isEmpty) {
      if (!mounted) {
        return;
      }
      setState(() => _cargandoSesion = false);
      return;
    }

    try {
      final perfilRemoto = await ApiClient.get('/api/auth/me/');
      final mapa = perfilRemoto as Map<String, dynamic>;
      await ApiClient.actualizarUsuarioLocal(mapa);
      if (!mounted) {
        return;
      }
      setState(() {
        _usuario = mapa;
        _cargandoSesion = false;
      });
    } catch (_) {
      final local = await ApiClient.getUsuarioLocal();
      if (!mounted) {
        return;
      }
      setState(() {
        _usuario = local;
        _cargandoSesion = false;
      });
    }
  }

  Future<void> _cerrarSesion() async {
    await ApiClient.cerrarSesion();
    if (!mounted) {
      return;
    }
    setState(() => _usuario = null);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HydroClean OS • Lavandería Industrial',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: _cargandoSesion
            ? const Scaffold(
                key: ValueKey<String>('splash'),
                body: Center(child: HydroDrumLogo(size: 64)),
              )
            : _usuario == null
            ? LoginScreen(
                key: const ValueKey<String>('login'),
                onAutenticado: (u) => setState(() => _usuario = u),
              )
            : RoleHomeShell(
                key: ValueKey<String>('shell-${_usuario!['email']}'),
                usuario: _usuario!,
                onRefrescarPerfil: _restaurarSesion,
                onCerrarSesion: _cerrarSesion,
              ),
      ),
    );
  }
}

class RoleHomeShell extends StatefulWidget {
  final Map<String, dynamic> usuario;
  final Future<void> Function() onRefrescarPerfil;
  final Future<void> Function() onCerrarSesion;

  const RoleHomeShell({
    super.key,
    required this.usuario,
    required this.onRefrescarPerfil,
    required this.onCerrarSesion,
  });

  @override
  State<RoleHomeShell> createState() => _RoleHomeShellState();
}

class _RoleHomeShellState extends State<RoleHomeShell> {
  int _indiceActual = 0;

  @override
  Widget build(BuildContext context) {
    final rol = (widget.usuario['rol'] ?? 'cliente').toString();
    final nombre = (widget.usuario['nombre'] ?? 'Usuario').toString();
    final email = (widget.usuario['email'] ?? '').toString();

    final List<Widget> pantallas;
    final List<(IconData, IconData, String)> navItems;

    if (rol == 'admin') {
      pantallas = const [
        AdminDashboardScreen(),
        AdminCatalogoScreen(),
        OperadorPlantaScreen(),
        AdminUsuariosScreen(),
        AdminAuditoriaScreen(),
      ];
      navItems = const [
        (Icons.dashboard_outlined, Icons.dashboard, 'Dashboard'),
        (Icons.tune_outlined, Icons.tune, 'Catálogo'),
        (
          Icons.precision_manufacturing_outlined,
          Icons.precision_manufacturing,
          'Planta',
        ),
        (Icons.group_outlined, Icons.group, 'Usuarios'),
        (Icons.history_edu_outlined, Icons.history_edu, 'Auditoría'),
      ];
    } else if (rol == 'operador') {
      pantallas = [
        const OperadorPlantaScreen(),
        RecomendadorScreen(usuario: widget.usuario),
        const SeguimientoScreen(),
        const CatalogoScreen(),
        AsistenteScreen(
          onIrARecomendador: () => setState(() => _indiceActual = 1),
        ),
      ];
      navItems = const [
        (
          Icons.precision_manufacturing_outlined,
          Icons.precision_manufacturing,
          'Planta',
        ),
        (Icons.add_circle_outline, Icons.add_circle, 'Nueva Orden'),
        (Icons.qr_code_scanner_outlined, Icons.qr_code_scanner, 'Folios'),
        (
          Icons.local_laundry_service_outlined,
          Icons.local_laundry_service,
          'Catálogo',
        ),
        (Icons.smart_toy_outlined, Icons.smart_toy, 'Asistente'),
      ];
    } else {
      pantallas = [
        ClienteInicioScreen(
          usuario: widget.usuario,
          onNuevaCotizacion: () => setState(() => _indiceActual = 2),
          onAbrirAsistente: () => setState(() => _indiceActual = 4),
        ),
        const CatalogoScreen(),
        RecomendadorScreen(usuario: widget.usuario),
        const SeguimientoScreen(),
        AsistenteScreen(
          onIrARecomendador: () => setState(() => _indiceActual = 2),
        ),
      ];
      navItems = const [
        (Icons.home_outlined, Icons.home, 'Inicio'),
        (
          Icons.local_laundry_service_outlined,
          Icons.local_laundry_service,
          'Catálogo',
        ),
        (Icons.auto_awesome_outlined, Icons.auto_awesome, 'Recomendar'),
        (Icons.qr_code_scanner_outlined, Icons.qr_code_scanner, 'Folios'),
        (Icons.smart_toy_outlined, Icons.smart_toy, 'Asistente'),
      ];
    }

    final idxSeguro = _indiceActual >= pantallas.length ? 0 : _indiceActual;

    final vistaConTransicion = AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.015, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<String>('$rol-$idxSeguro'),
        child: pantallas[idxSeguro],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final esDesktop = constraints.maxWidth >= 860;

        if (esDesktop) {
          return Scaffold(
            body: Row(
              children: [
                Container(
                  width: 256,
                  color: AppColors.navyDark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          HydroDrumLogo(size: 40),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'HYDROCLEAN OS',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                Text(
                                  'Control Industrial',
                                  style: TextStyle(
                                    color: Color(0xFF7DD3FC),
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(255, 255, 255, 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.sterileTeal,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const PulsingStatusDot(
                                    color: Colors.white,
                                    size: 5,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    rol.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              nombre,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      ...List.generate(navItems.length, (i) {
                        final activo = i == idxSeguro;
                        final item = navItems[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: InkWell(
                            onTap: () => setState(() => _indiceActual = i),
                            borderRadius: BorderRadius.circular(12),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: activo
                                    ? AppColors.hydroCyan
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: activo
                                    ? const [
                                        BoxShadow(
                                          color: Color.fromRGBO(
                                            2,
                                            132,
                                            199,
                                            0.35,
                                          ),
                                          blurRadius: 10,
                                          offset: Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    activo ? item.$2 : item.$1,
                                    color: activo
                                        ? Colors.white
                                        : const Color(0xFFCBD5E1),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    item.$3,
                                    style: TextStyle(
                                      color: activo
                                          ? Colors.white
                                          : const Color(0xFFCBD5E1),
                                      fontWeight: activo
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                      const Spacer(),
                      const Divider(color: Color.fromRGBO(255, 255, 255, 0.14)),
                      ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                        ),
                        leading: const Icon(
                          Icons.sync,
                          color: Color(0xFF7DD3FC),
                          size: 20,
                        ),
                        title: const Text(
                          'Sincronizar rol',
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                        onTap: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          await widget.onRefrescarPerfil();
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Sesión y permisos sincronizados.'),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                        ),
                        leading: const Icon(
                          Icons.settings_outlined,
                          color: Color(0xFFCBD5E1),
                          size: 20,
                        ),
                        title: const Text(
                          'Servidor API',
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (_) => const ConfigUrlDialog(),
                          );
                        },
                      ),
                      ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                        ),
                        leading: const Icon(
                          Icons.logout,
                          color: Color(0xFFFCA5A5),
                          size: 20,
                        ),
                        title: const Text(
                          'Cerrar sesión',
                          style: TextStyle(
                            color: Color(0xFFFCA5A5),
                            fontSize: 13,
                          ),
                        ),
                        onTap: widget.onCerrarSesion,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: vistaConTransicion,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const HydroDrumLogo(size: 30),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text('HydroClean OS', overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.sterileTeal,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    rol.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Sincronizar sesión',
                icon: const Icon(Icons.sync),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await widget.onRefrescarPerfil();
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Sesión y permisos sincronizados.'),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Servidor API',
                icon: const Icon(Icons.settings_outlined),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => const ConfigUrlDialog(),
                  );
                },
              ),
              IconButton(
                tooltip: 'Cerrar sesión',
                icon: const Icon(Icons.logout),
                onPressed: widget.onCerrarSesion,
              ),
            ],
          ),
          body: vistaConTransicion,
          bottomNavigationBar: NavigationBar(
            backgroundColor: AppColors.surfaceWhite,
            indicatorColor: AppColors.hydroLight,
            selectedIndex: idxSeguro,
            onDestinationSelected: (idx) => setState(() => _indiceActual = idx),
            destinations: navItems
                .map(
                  (item) => NavigationDestination(
                    icon: Icon(item.$1),
                    selectedIcon: Icon(item.$2, color: AppColors.hydroCyan),
                    label: item.$3,
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';

class AdminUsuariosScreen extends StatefulWidget {
  const AdminUsuariosScreen({super.key});

  @override
  State<AdminUsuariosScreen> createState() => _AdminUsuariosScreenState();
}

class _AdminUsuariosScreenState extends State<AdminUsuariosScreen> {
  List<dynamic> _usuarios = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);
    try {
      final data = await ApiClient.get('/api/admin/usuarios/');
      if (!mounted) {
        return;
      }
      setState(() {
        _usuarios = data as List<dynamic>;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _cargando = false);
    }
  }

  Future<void> _cambiarRol(int id, String nuevoRol) async {
    try {
      await ApiClient.patch('/api/admin/usuarios/$id/rol/', {'rol': nuevoRol});
      _cargar();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Rol actualizado a ${nuevoRol.toUpperCase()}'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.red, content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _cargar,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _usuarios.length,
        itemBuilder: (context, index) {
          final u = _usuarios[index] as Map<String, dynamic>;
          final rolActual = u['rol'].toString();
          final colorRol = rolActual == 'admin'
              ? AppColors.navyDark
              : (rolActual == 'operador'
                    ? AppColors.hydroCyan
                    : AppColors.sterileTeal);

          return AnimatedEntrance(
            index: index,
            child: IndustrialCard(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: colorRol,
                    child: Icon(
                      rolActual == 'admin'
                          ? Icons.admin_panel_settings
                          : (rolActual == 'operador'
                                ? Icons.precision_manufacturing
                                : Icons.business),
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          u['nombre'].toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          u['email'].toString(),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                        if ((u['empresa_nombre'] ?? '').toString().isNotEmpty)
                          Text(
                            'Empresa: ${u['empresa_nombre']}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.navyDark,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderSlate),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: rolActual,
                        items: const [
                          DropdownMenuItem(
                            value: 'cliente',
                            child: Text('Cliente'),
                          ),
                          DropdownMenuItem(
                            value: 'operador',
                            child: Text('Operador'),
                          ),
                          DropdownMenuItem(
                            value: 'admin',
                            child: Text('Admin'),
                          ),
                        ],
                        onChanged: (nuevo) {
                          if (nuevo != null && nuevo != rolActual) {
                            _cambiarRol(u['id'] as int, nuevo);
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

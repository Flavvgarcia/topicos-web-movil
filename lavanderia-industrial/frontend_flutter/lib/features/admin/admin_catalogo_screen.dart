import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';

class AdminCatalogoScreen extends StatefulWidget {
  const AdminCatalogoScreen({super.key});

  @override
  State<AdminCatalogoScreen> createState() => _AdminCatalogoScreenState();
}

class _AdminCatalogoScreenState extends State<AdminCatalogoScreen> {
  List<dynamic> _programas = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);
    try {
      final data = await ApiClient.get('/api/catalogo/');
      if (!mounted) {
        return;
      }
      setState(() {
        _programas = data as List<dynamic>;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _cargando = false);
    }
  }

  Future<void> _abrirFormulario([Map<String, dynamic>? programa]) async {
    final esEdicion = programa != null;
    final codigoCtrl = TextEditingController(
      text: programa?['codigo_clase'] ?? '',
    );
    final nombreCtrl = TextEditingController(text: programa?['nombre'] ?? '');
    final descCtrl = TextEditingController(
      text: programa?['descripcion'] ?? '',
    );
    final tempCtrl = TextEditingController(
      text: '${programa?['temperatura_c'] ?? 45}',
    );
    final durCtrl = TextEditingController(
      text: '${programa?['duracion_min'] ?? 50}',
    );
    final tarifaCtrl = TextEditingController(
      text: '${programa?['tarifa_por_kg'] ?? 25.0}',
    );
    final quimCtrl = TextEditingController(
      text: programa?['quimicos_base'] ?? '',
    );

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          esEdicion ? 'Editar Ciclo de Lavado' : 'Nuevo Ciclo de Lavado',
        ),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: codigoCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Código técnico (ej. Ciclo_Especial_50C)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre comercial',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Descripción operativa',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: tempCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Temp (°C)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: durCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Duración (min)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: tarifaCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Tarifa por kg (MXN)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: quimCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Fórmula química / detergentes',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final payload = {
                'codigo_clase': codigoCtrl.text.trim(),
                'nombre': nombreCtrl.text.trim(),
                'descripcion': descCtrl.text.trim(),
                'temperatura_c': int.tryParse(tempCtrl.text) ?? 45,
                'duracion_min': int.tryParse(durCtrl.text) ?? 50,
                'tarifa_por_kg': double.tryParse(tarifaCtrl.text) ?? 25.0,
                'quimicos_base': quimCtrl.text.trim(),
              };
              try {
                if (esEdicion) {
                  await ApiClient.put(
                    '/api/admin/catalogo/${programa['id']}/',
                    payload,
                  );
                } else {
                  await ApiClient.post('/api/admin/catalogo/', payload);
                }
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                }
                _cargar();
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: Colors.red,
                      content: Text(e.toString()),
                    ),
                  );
                }
              }
            },
            child: const Text('Guardar Ciclo'),
          ),
        ],
      ),
    );
  }

  Future<void> _eliminar(int id, String nombre) async {
    try {
      await ApiClient.delete('/api/admin/catalogo/$id/');
      _cargar();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('No se pudo eliminar $nombre: $e'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Programa'),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _cargar,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 88),
                itemCount: _programas.length,
                itemBuilder: (context, index) {
                  final p = _programas[index] as Map<String, dynamic>;
                  final temp = (p['temperatura_c'] as num?)?.toInt() ?? 40;
                  final altaTemp = temp >= 65;

                  return AnimatedEntrance(
                    index: index,
                    child: IndustrialCard(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: altaTemp
                                      ? AppColors.thermalLight
                                      : AppColors.hydroLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.thermostat,
                                      size: 15,
                                      color: altaTemp
                                          ? AppColors.thermalOrange
                                          : AppColors.hydroCyan,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '$temp °C',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                        color: altaTemp
                                            ? AppColors.thermalOrange
                                            : AppColors.hydroCyan,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.borderSlate,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.timer_outlined,
                                      size: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${p['duracion_min']} min',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '\$${p['tarifa_por_kg']} / kg',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.sterileTeal,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            p['nombre'].toString(),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if ((p['descripcion'] ?? '')
                              .toString()
                              .isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              p['descripcion'].toString(),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(
                                Icons.science_outlined,
                                size: 16,
                                color: AppColors.hydroCyan,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  p['quimicos_base'].toString(),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Editar programa',
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: AppColors.navyDark,
                                ),
                                onPressed: () => _abrirFormulario(p),
                              ),
                              IconButton(
                                tooltip: 'Eliminar programa',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () => _eliminar(
                                  p['id'] as int,
                                  p['nombre'].toString(),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';

class ClienteInicioScreen extends StatefulWidget {
  final Map<String, dynamic> usuario;
  final VoidCallback onNuevaCotizacion;
  final VoidCallback onAbrirAsistente;

  const ClienteInicioScreen({
    super.key,
    required this.usuario,
    required this.onNuevaCotizacion,
    required this.onAbrirAsistente,
  });

  @override
  State<ClienteInicioScreen> createState() => _ClienteInicioScreenState();
}

class _ClienteInicioScreenState extends State<ClienteInicioScreen> {
  List<dynamic> _ordenes = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarMisOrdenes();
  }

  Future<void> _cargarMisOrdenes() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final data = await ApiClient.get('/api/ordenes/');
      if (!mounted) {
        return;
      }
      setState(() {
        _ordenes = data as List<dynamic>;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final empresa =
        (widget.usuario['empresa_nombre'] ?? '').toString().isNotEmpty
        ? widget.usuario['empresa_nombre'].toString()
        : widget.usuario['nombre'].toString();
    final sector = (widget.usuario['sector_default'] ?? 'hoteleria').toString();
    final activas = _ordenes
        .where((o) => o['estado_proceso'] != 'entregado')
        .length;

    return RefreshIndicator(
      onRefresh: _cargarMisOrdenes,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AnimatedEntrance(
            index: 0,
            child: WaveBackground(
              borderRadius: BorderRadius.circular(20),
              padding: const EdgeInsets.all(24),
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
                          color: const Color.fromRGBO(255, 255, 255, 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'PORTAL CLIENTE B2B • ${sector.toUpperCase()}',
                          style: const TextStyle(
                            color: Color(0xFF7DD3FC),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.sterileTeal,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const PulsingStatusDot(
                              color: Colors.white,
                              size: 6,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$activas lotes activos',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    empresa,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Solicita recomendaciones de ciclo con IA, programa recolecciones y audita el avance térmico de tus lotes.',
                    style: TextStyle(color: Color(0xFFE2E8F0), fontSize: 13.5),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: widget.onNuevaCotizacion,
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Cotizar Nuevo Lote'),
                      ),
                      OutlinedButton.icon(
                        onPressed: widget.onAbrirAsistente,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFF7DD3FC)),
                        ),
                        icon: const Icon(Icons.smart_toy_outlined),
                        label: const Text('Asistente Técnico IA'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Icon(
                Icons.local_laundry_service,
                color: AppColors.navyDark,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Trazabilidad de Lotes en Planta',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Actualizar',
                onPressed: _cargarMisOrdenes,
                icon: const Icon(Icons.refresh, color: AppColors.hydroCyan),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_cargando)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            IndustrialCard(
              interactive: false,
              color: Colors.red.shade50,
              borderColor: Colors.red.shade200,
              child: Text(
                _error!,
                style: TextStyle(color: Colors.red.shade900),
              ),
            )
          else if (_ordenes.isEmpty)
            AnimatedEntrance(
              index: 1,
              child: IndustrialCard(
                interactive: false,
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    const HydroDrumLogo(size: 56),
                    const SizedBox(height: 14),
                    const Text(
                      'Aún no tienes lotes registrados',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Evalúa el peso, textil y nivel de suciedad de tu carga para generar tu primer folio de planta.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: widget.onNuevaCotizacion,
                      icon: const Icon(Icons.add),
                      label: const Text('Crear Primera Cotización'),
                    ),
                  ],
                ),
              ),
            )
          else
            ...List.generate(_ordenes.length, (idx) {
              final o = _ordenes[idx] as Map<String, dynamic>;
              final estado = o['estado_proceso'].toString();
              final express = o['servicio_express'] == true;
              return AnimatedEntrance(
                index: idx + 1,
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
                              color: AppColors.navyDark,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              o['folio'].toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          if (express) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.thermalLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'EXPRESS',
                                style: TextStyle(
                                  color: AppColors.thermalOrange,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          EstadoLoteBadge(estado: estado),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  o['clase_final'].toString(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Carga: ${o['peso_kg']} kg • Textil: ${o['tipo_textil']} • Suciedad: ${o['nivel_suciedad']}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '\$${o['total_cobrar']} MXN',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navyDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      EtapaStepperBar(estadoActual: estado),
                      if ((o['notas_planta'] ?? '').toString().isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.borderSlate),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.engineering_outlined,
                                size: 16,
                                color: AppColors.hydroCyan,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Bitácora de planta: ${o['notas_planta']}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, dynamic>? _data;
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarDashboard();
  }

  Future<void> _cargarDashboard() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final res = await ApiClient.get('/api/admin/dashboard/');
      if (!mounted) {
        return;
      }
      setState(() {
        _data = res as Map<String, dynamic>;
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

  Widget _kpiCard({
    required int index,
    required String titulo,
    required double valorNumerico,
    String prefix = '',
    String suffix = '',
    int decimals = 0,
    required String subtitulo,
    required IconData icono,
    required Color accent,
    required Color softBg,
  }) {
    return AnimatedEntrance(
      index: index,
      child: IndustrialCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: softBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icono, color: accent, size: 22),
                ),
                Text(
                  subtitulo,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedCounterText(
              value: valorNumerico,
              prefix: prefix,
              suffix: suffix,
              decimals: decimals,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _cargarDashboard,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    final resumen = _data!['resumen'] as Map<String, dynamic>;
    final porEstado = (_data!['por_estado'] as List<dynamic>?) ?? [];
    final porPrograma = (_data!['por_programa'] as List<dynamic>?) ?? [];

    final ingresos =
        double.tryParse(resumen['ingresos_totales'].toString()) ?? 0.0;
    final kgTotales = double.tryParse(resumen['kg_totales'].toString()) ?? 0.0;
    final totalOrdenes =
        double.tryParse(resumen['total_ordenes'].toString()) ?? 0.0;
    final corregidas =
        double.tryParse(resumen['corregidas_por_reglas'].toString()) ?? 0.0;

    return RefreshIndicator(
      onRefresh: _cargarDashboard,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cols = constraints.maxWidth >= 900 ? 4 : 2;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Analítica Operativa de Planta',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Indicadores de facturación, tonelaje textil y cumplimiento sanitario',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Actualizar métricas',
                    onPressed: _cargarDashboard,
                    icon: const Icon(Icons.refresh, color: AppColors.hydroCyan),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: cols == 4 ? 1.35 : 1.3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _kpiCard(
                    index: 0,
                    titulo: 'Ingresos Facturados',
                    valorNumerico: ingresos,
                    prefix: '\$',
                    decimals: 2,
                    subtitulo: 'MXN',
                    icono: Icons.payments_outlined,
                    accent: AppColors.sterileTeal,
                    softBg: AppColors.sterileLight,
                  ),
                  _kpiCard(
                    index: 1,
                    titulo: 'Tonelaje Procesado',
                    valorNumerico: kgTotales,
                    suffix: ' kg',
                    decimals: 1,
                    subtitulo: 'CARGA',
                    icono: Icons.scale_outlined,
                    accent: AppColors.hydroCyan,
                    softBg: AppColors.hydroLight,
                  ),
                  _kpiCard(
                    index: 2,
                    titulo: 'Folios de Planta',
                    valorNumerico: totalOrdenes,
                    subtitulo: 'LOTES',
                    icono: Icons.receipt_long_outlined,
                    accent: AppColors.navyDark,
                    softBg: const Color(0xFFE2E8F0),
                  ),
                  _kpiCard(
                    index: 3,
                    titulo: 'Ajustes Sanitarios',
                    valorNumerico: corregidas,
                    subtitulo: 'REGLAS',
                    icono: Icons.health_and_safety_outlined,
                    accent: AppColors.thermalOrange,
                    softBg: AppColors.thermalLight,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              AnimatedEntrance(
                index: 4,
                child: IndustrialCard(
                  interactive: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Distribución de Lotes por Etapa',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (porEstado.isEmpty)
                        const Text('Sin lotes registrados aún.')
                      else
                        ...porEstado.map((e) {
                          final count = (e['total'] as num).toDouble();
                          final ratio = totalOrdenes > 0
                              ? (count / totalOrdenes).clamp(0.0, 1.0)
                              : 0.0;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    EstadoLoteBadge(
                                      estado: e['estado_proceso'].toString(),
                                    ),
                                    Text(
                                      '${e['total']} lotes',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                TweenAnimationBuilder<double>(
                                  tween: Tween<double>(begin: 0, end: ratio),
                                  duration: const Duration(milliseconds: 750),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, val, _) {
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: val,
                                        minHeight: 8,
                                        backgroundColor:
                                            AppColors.surfaceSubtle,
                                        color: AppColors.hydroCyan,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              AnimatedEntrance(
                index: 5,
                child: IndustrialCard(
                  interactive: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Demanda por Programa de Lavado',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (porPrograma.isEmpty)
                        const Text('Sin datos de ciclos.')
                      else
                        ...porPrograma.map((p) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderSlate),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.local_laundry_service,
                                  color: AppColors.hydroCyan,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p['clase_final'].toString(),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${p['kg']} kg procesados',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.navyDark,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${p['total']} lotes',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

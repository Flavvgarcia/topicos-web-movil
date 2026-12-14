import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';

class AdminAuditoriaScreen extends StatefulWidget {
  const AdminAuditoriaScreen({super.key});

  @override
  State<AdminAuditoriaScreen> createState() => _AdminAuditoriaScreenState();
}

class _AdminAuditoriaScreenState extends State<AdminAuditoriaScreen> {
  List<dynamic> _registros = [];
  Map<String, dynamic>? _reporteIA;
  bool _cargando = true;
  bool _analizandoIA = false;
  String? _errorIA;

  @override
  void initState() {
    super.initState();
    _cargarTodo();
  }

  Future<void> _cargarTodo() async {
    setState(() {
      _cargando = true;
      _errorIA = null;
    });
    try {
      final results = await Future.wait([
        ApiClient.get('/api/admin/auditoria/'),
        ApiClient.get('/api/admin/auditoria/ia/'),
      ]);
      if (!mounted) {
        return;
      }
      setState(() {
        _registros = results[0] as List<dynamic>;
        _reporteIA = results[1] as Map<String, dynamic>;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorIA = e.toString().replaceFirst('Exception: ', '');
        _cargando = false;
      });
    }
  }

  Future<void> _ejecutarAuditoriaIA() async {
    setState(() {
      _analizandoIA = true;
      _errorIA = null;
    });
    try {
      final res = await ApiClient.post('/api/admin/auditoria/ia/', {});
      if (!mounted) {
        return;
      }
      setState(() {
        _reporteIA = res as Map<String, dynamic>;
        _analizandoIA = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.sterileTeal,
          content: Text(
            'Diagnóstico de Auditoría IA actualizado correctamente.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _analizandoIA = false;
        _errorIA = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  (Color, Color, IconData) _estiloSeveridad(String sev) {
    switch (sev.toUpperCase()) {
      case 'ALTA':
        return (
          const Color(0xFFDC2626),
          const Color(0xFFFEE2E2),
          Icons.gpp_maybe_outlined,
        );
      case 'MEDIA':
        return (
          AppColors.thermalOrange,
          AppColors.thermalLight,
          Icons.warning_amber_rounded,
        );
      default:
        return (
          AppColors.sterileTeal,
          AppColors.sterileLight,
          Icons.verified_outlined,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    final saludPct =
        (_reporteIA?['salud_operativa_pct'] as num?)?.toDouble() ?? 100.0;
    final estadoGen = (_reporteIA?['estado_general'] ?? 'ÓPTIMO').toString();
    final modeloNombre =
        (_reporteIA?['modelo_auditor'] ?? 'IsolationForest + Gobernanza ML')
            .toString();
    final metricas = (_reporteIA?['metricas'] as Map<String, dynamic>?) ?? {};
    final hallazgos = (_reporteIA?['hallazgos'] as List<dynamic>?) ?? [];
    final driftPct = (metricas['tasa_drift_pct'] as num?)?.toDouble() ?? 0.0;
    final anomaliasCount =
        (metricas['anomalias_estadisticas'] as num?)?.toDouble() ?? 0.0;

    return RefreshIndicator(
      onRefresh: _cargarTodo,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AnimatedEntrance(
            index: 0,
            child: WaveBackground(
              borderRadius: BorderRadius.circular(20),
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const HydroDrumLogo(size: 46),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Auditoría Inteligente con IA',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              modeloNombre,
                              style: const TextStyle(
                                color: Color(0xFF7DD3FC),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: saludPct >= 85
                              ? AppColors.sterileTeal
                              : AppColors.thermalOrange,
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
                              estadoGen,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(255, 255, 255, 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.health_and_safety,
                              color: Color(0xFF7DD3FC),
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'ÍNDICE DE CUMPLIMIENTO',
                                  style: TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                AnimatedCounterText(
                                  value: saludPct,
                                  suffix: '%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(255, 255, 255, 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.model_training,
                              color: Color(0xFF7DD3FC),
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'MODEL DRIFT (REGLAS)',
                                  style: TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                AnimatedCounterText(
                                  value: driftPct,
                                  suffix: '%',
                                  decimals: 1,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color.fromRGBO(255, 255, 255, 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.analytics_outlined,
                              color: Color(0xFF7DD3FC),
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'OUTLIERS ISOLATION FOREST',
                                  style: TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                AnimatedCounterText(
                                  value: anomaliasCount,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: _analizandoIA ? null : _ejecutarAuditoriaIA,
                        icon: _analizandoIA
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.auto_awesome),
                        label: Text(
                          _analizandoIA
                              ? 'Auditando...'
                              : 'Re-ejecutar Auditoría IA',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_errorIA != null) ...[
            const SizedBox(height: 14),
            IndustrialCard(
              interactive: false,
              color: Colors.red.shade50,
              borderColor: Colors.red.shade200,
              child: Text(
                _errorIA!,
                style: TextStyle(color: Colors.red.shade900),
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            'Hallazgos y Dictamen del Motor Auditor',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(hallazgos.length, (i) {
            final h = hallazgos[i] as Map<String, dynamic>;
            final sev = (h['severidad'] ?? 'BAJA').toString();
            final estilo = _estiloSeveridad(sev);
            return AnimatedEntrance(
              index: i + 1,
              child: IndustrialCard(
                margin: const EdgeInsets.only(bottom: 12),
                borderColor: estilo.$2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: estilo.$2,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(estilo.$3, size: 15, color: estilo.$1),
                              const SizedBox(width: 5),
                              Text(
                                'SEVERIDAD $sev',
                                style: TextStyle(
                                  color: estilo.$1,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          (h['categoria'] ?? '').toString(),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      (h['titulo'] ?? '').toString(),
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (h['detalle'] ?? '').toString(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.tips_and_updates_outlined,
                            size: 16,
                            color: AppColors.hydroCyan,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Acción recomendada: ${h['recomendacion']}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(
                Icons.history_edu,
                color: AppColors.navyDark,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Bitácora Cronológica de Planta (${_registros.length})',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...List.generate(_registros.length, (index) {
            final r = _registros[index] as Map<String, dynamic>;
            return AnimatedEntrance(
              index: index + hallazgos.length + 1,
              child: IndustrialCard(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.sterileLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.sterileTeal,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r['accion'].toString(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            r['detalle'].toString(),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Responsable: ${r['actor']} • ${r['fecha']}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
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

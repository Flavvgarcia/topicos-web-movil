import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';

class RecomendadorScreen extends StatefulWidget {
  final Map<String, dynamic>? usuario;

  const RecomendadorScreen({super.key, this.usuario});

  @override
  State<RecomendadorScreen> createState() => _RecomendadorScreenState();
}

class _RecomendadorScreenState extends State<RecomendadorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _clienteCtrl;
  final _pesoCtrl = TextEditingController(text: '25');

  late String _sector;
  String _textil = 'algodon';
  String _suciedad = 'media';
  bool _express = false;
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    final empresa = widget.usuario?['empresa_nombre']?.toString() ?? '';
    final nombre = widget.usuario?['nombre']?.toString() ?? 'Clínica Santa Fe';
    _clienteCtrl = TextEditingController(
      text: empresa.isNotEmpty ? empresa : nombre,
    );

    final sectorUsuario =
        widget.usuario?['sector_default']?.toString() ?? 'hoteleria';
    const validos = {'hoteleria', 'hospitalario', 'restaurante', 'industrial'};
    _sector = validos.contains(sectorUsuario) ? sectorUsuario : 'hoteleria';
  }

  Future<void> _solicitarRecomendacion() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _cargando = true);

    final payload = {
      'cliente_nombre': _clienteCtrl.text.trim(),
      'peso_kg': double.parse(_pesoCtrl.text.trim()),
      'sector_cliente': _sector,
      'tipo_textil': _textil,
      'nivel_suciedad': _suciedad,
      'servicio_express': _express,
    };

    try {
      final resultado = await ApiClient.post('/api/recomendar/', payload);
      if (!mounted) {
        return;
      }
      setState(() => _cargando = false);
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, animation, _) => FadeTransition(
            opacity: animation,
            child: ResultadoRecomendacionScreen(
              entrada: payload,
              resultado: resultado as Map<String, dynamic>,
            ),
          ),
          transitionDuration: const Duration(milliseconds: 280),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _cargando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  Widget _visualSelector({
    required String titulo,
    required String valorActual,
    required List<(String, String, IconData)> opciones,
    required ValueChanged<String> onSelect,
    Color activeColor = AppColors.hydroCyan,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
            color: AppColors.navyDark,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: opciones.map((op) {
            final seleccionado = valorActual == op.$1;
            return GestureDetector(
              onTap: () => onSelect(op.$1),
              child: AnimatedScale(
                scale: seleccionado ? 1.03 : 1.0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutBack,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: seleccionado ? activeColor : AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: seleccionado ? activeColor : AppColors.borderSlate,
                      width: seleccionado ? 1.6 : 1,
                    ),
                    boxShadow: seleccionado
                        ? const [
                            BoxShadow(
                              color: Color.fromRGBO(2, 132, 199, 0.2),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        op.$3,
                        size: 18,
                        color: seleccionado ? Colors.white : AppColors.navyDark,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        op.$2,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: seleccionado
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedEntrance(
              index: 0,
              child: WaveBackground(
                borderRadius: BorderRadius.circular(18),
                padding: const EdgeInsets.all(20),
                child: const Row(
                  children: [
                    HydroDrumLogo(size: 46),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Motor Inteligente de Dosificación y Ciclo',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Combina clasificación ML con reglas sanitarias para calcular temperatura, químicos y tarifa exacta.',
                            style: TextStyle(
                              color: Color(0xFFCBD5E1),
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            AnimatedEntrance(
              index: 1,
              child: IndustrialCard(
                interactive: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      '1. Datos del Cliente y Tonelaje',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _clienteCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Cliente / Empresa B2B',
                        prefixIcon: Icon(Icons.business_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ingresa el cliente'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _pesoCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Peso total del lote (kg)',
                        prefixIcon: Icon(Icons.scale_outlined),
                        suffixText: 'kg',
                      ),
                      validator: (v) {
                        final numVal = double.tryParse(v ?? '');
                        if (numVal == null || numVal <= 0) {
                          return 'Ingresa un peso válido mayor a 0';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: ['15', '25', '50', '100', '200'].map((kg) {
                        return ActionChip(
                          label: Text('$kg kg'),
                          onPressed: () => setState(() => _pesoCtrl.text = kg),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            AnimatedEntrance(
              index: 2,
              child: IndustrialCard(
                interactive: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '2. Especificaciones Técnicas del Textil',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _visualSelector(
                      titulo: 'Sector de procedencia',
                      valorActual: _sector,
                      opciones: const [
                        ('hoteleria', 'Hotelería', Icons.king_bed_outlined),
                        (
                          'hospitalario',
                          'Hospitalario',
                          Icons.local_hospital_outlined,
                        ),
                        (
                          'restaurante',
                          'Restaurante',
                          Icons.restaurant_outlined,
                        ),
                        (
                          'industrial',
                          'Industrial',
                          Icons.precision_manufacturing_outlined,
                        ),
                      ],
                      onSelect: (v) => setState(() => _sector = v),
                    ),
                    const SizedBox(height: 18),
                    _visualSelector(
                      titulo: 'Composición de fibra',
                      valorActual: _textil,
                      activeColor: AppColors.navyDark,
                      opciones: const [
                        ('algodon', 'Algodón', Icons.checkroom_outlined),
                        ('poliester', 'Poliéster', Icons.layers_outlined),
                        ('lino', 'Lino fino', Icons.spa_outlined),
                        (
                          'quirurgico',
                          'Quirúrgico',
                          Icons.medical_services_outlined,
                        ),
                      ],
                      onSelect: (v) => setState(() => _textil = v),
                    ),
                    const SizedBox(height: 18),
                    _visualSelector(
                      titulo: 'Grado de contaminación / suciedad',
                      valorActual: _suciedad,
                      activeColor: _suciedad == 'biologica'
                          ? AppColors.thermalOrange
                          : AppColors.sterileTeal,
                      opciones: const [
                        ('ligera', 'Ligera', Icons.water_drop_outlined),
                        ('media', 'Media', Icons.opacity),
                        ('grasa', 'Grasa / Aceite', Icons.oil_barrel_outlined),
                        ('biologica', 'Biológica', Icons.warning_amber_rounded),
                      ],
                      onSelect: (v) => setState(() => _suciedad = v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            AnimatedEntrance(
              index: 3,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                decoration: BoxDecoration(
                  color: _express
                      ? AppColors.thermalLight
                      : AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _express
                        ? AppColors.thermalOrange
                        : AppColors.borderSlate,
                    width: _express ? 1.5 : 1.0,
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Icon(
                    Icons.bolt,
                    color: _express
                        ? AppColors.thermalOrange
                        : AppColors.textSecondary,
                    size: 28,
                  ),
                  title: const Text(
                    'Prioridad Express (< 12 horas)',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Asignación inmediata de línea de lavado (+20% tarifa)',
                  ),
                  value: _express,
                  onChanged: (v) => setState(() => _express = v),
                ),
              ),
            ),
            const SizedBox(height: 22),
            AnimatedEntrance(
              index: 4,
              child: FilledButton.icon(
                onPressed: _cargando ? null : _solicitarRecomendacion,
                icon: _cargando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(
                  _cargando
                      ? 'Calculando ciclo óptimo...'
                      : 'Analizar Lote y Cotizar',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navyDark,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ResultadoRecomendacionScreen extends StatefulWidget {
  final Map<String, dynamic> entrada;
  final Map<String, dynamic> resultado;

  const ResultadoRecomendacionScreen({
    super.key,
    required this.entrada,
    required this.resultado,
  });

  @override
  State<ResultadoRecomendacionScreen> createState() =>
      _ResultadoRecomendacionScreenState();
}

class _ResultadoRecomendacionScreenState
    extends State<ResultadoRecomendacionScreen> {
  bool _guardando = false;

  Future<void> _confirmarOrden() async {
    setState(() => _guardando = true);
    try {
      final ordenCreada = await ApiClient.post('/api/ordenes/', widget.entrada);
      if (!mounted) {
        return;
      }
      setState(() => _guardando = false);
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, animation, _) => FadeTransition(
            opacity: animation,
            child: ConfirmacionFolioScreen(
              orden: ordenCreada as Map<String, dynamic>,
            ),
          ),
          transitionDuration: const Duration(milliseconds: 280),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red, content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final res = widget.resultado;
    final corregido = res['corregido_por_reglas'] == true;
    final confianzaPct = (res['confianza'] as num).toDouble() * 100;
    final costoEstimado =
        double.tryParse(res['costo_estimado'].toString()) ?? 0.0;
    final ranking = (res['ranking_alternativas'] as List<dynamic>?) ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Dictamen Técnico de Lavado')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedEntrance(
                  index: 0,
                  child: WaveBackground(
                    borderRadius: BorderRadius.circular(20),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PROGRAMA INDUSTRIAL RECOMENDADO',
                          style: TextStyle(
                            color: Color(0xFF7DD3FC),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          res['nombre_programa'].toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.sterileTeal,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: AnimatedCounterText(
                                value: confianzaPct,
                                prefix: 'Confianza IA: ',
                                suffix: '%',
                                decimals: 1,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: AnimatedCounterText(
                                value: costoEstimado,
                                prefix: 'Total: \$',
                                suffix: ' MXN',
                                decimals: 2,
                                style: const TextStyle(
                                  color: AppColors.navyDark,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if ((res['explicacion_tecnica'] ?? '')
                            .toString()
                            .isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text(
                            res['explicacion_tecnica'].toString(),
                            style: const TextStyle(
                              color: Color(0xFFE2E8F0),
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (corregido)
                  AnimatedEntrance(
                    index: 1,
                    child: IndustrialCard(
                      interactive: false,
                      color: AppColors.sanitaryLight,
                      borderColor: AppColors.sanitaryAmber,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.health_and_safety,
                                color: AppColors.sanitaryAmber,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'PROTOCOLO SANITARIO APLICADO',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF92400E),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Predicción base del modelo: ${res['clase_predicha']}',
                          ),
                          const SizedBox(height: 4),
                          Text(
                            res['motivo_correccion'].toString(),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                AnimatedEntrance(
                  index: 2,
                  child: IndustrialCard(
                    interactive: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Probabilidades Evaluadas por el Modelo',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ...ranking.map((r) {
                          final prob = (r['probabilidad'] as num).toDouble();
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      r['clase'].toString(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${(prob * 100).toStringAsFixed(1)}%',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.hydroCyan,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                TweenAnimationBuilder<double>(
                                  tween: Tween<double>(begin: 0, end: prob),
                                  duration: const Duration(milliseconds: 700),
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
                const SizedBox(height: 22),
                AnimatedEntrance(
                  index: 3,
                  child: FilledButton.icon(
                    onPressed: _guardando ? null : _confirmarOrden,
                    icon: _guardando
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: const Text(
                      'Confirmar Lote y Generar Folio de Planta',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.sterileTeal,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ConfirmacionFolioScreen extends StatelessWidget {
  final Map<String, dynamic> orden;

  const ConfirmacionFolioScreen({super.key, required this.orden});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Folio Generado')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: AnimatedEntrance(
              index: 0,
              child: IndustrialCard(
                interactive: false,
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.4, end: 1.0),
                      duration: const Duration(milliseconds: 520),
                      curve: Curves.elasticOut,
                      builder: (context, scale, child) {
                        return Transform.scale(scale: scale, child: child);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: AppColors.sterileLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.verified,
                          color: AppColors.sterileTeal,
                          size: 52,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      '¡Orden ingresada a planta!',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.navyDark,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SelectableText(
                        orden['folio'].toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Cliente: ${orden['cliente_nombre']}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text('Ciclo asignado: ${orden['clase_final']}'),
                    const SizedBox(height: 6),
                    Text(
                      'Total: \$${orden['total_cobrar']} MXN',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.sterileTeal,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Volver al Panel'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

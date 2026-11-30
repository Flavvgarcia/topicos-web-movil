import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';

class RecomendadorScreen extends StatefulWidget {
  const RecomendadorScreen({super.key});

  @override
  State<RecomendadorScreen> createState() => _RecomendadorScreenState();
}

class _RecomendadorScreenState extends State<RecomendadorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clienteCtrl = TextEditingController(text: 'Clínica Santa Fe');
  final _pesoCtrl = TextEditingController(text: '15');

  String _sector = 'hospitalario';
  String _textil = 'algodon';
  String _suciedad = 'ligera';
  bool _express = false;
  bool _cargando = false;

  Future<void> _solicitarRecomendacion() async {
    if (!_formKey.currentState!.validate()) return;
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
      if (!mounted) return;
      setState(() => _cargando = false);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultadoRecomendacionScreen(
            entrada: payload,
            resultado: resultado as Map<String, dynamic>,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _cargando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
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
            Text(
              'Evaluar Lote Industrial',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text('El modelo ML y las reglas sanitarias determinarán el ciclo óptimo.'),
            const SizedBox(height: 20),
            TextFormField(
              controller: _clienteCtrl,
              decoration: const InputDecoration(
                labelText: 'Cliente / Empresa B2B',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Ingresa el cliente' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _pesoCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Peso total del lote (kg)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final numVal = double.tryParse(v ?? '');
                if (numVal == null || numVal <= 0) return 'Ingresa un peso válido mayor a 0';
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _sector,
              decoration: const InputDecoration(labelText: 'Sector del Cliente', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'hoteleria', child: Text('Hotelería')),
                DropdownMenuItem(value: 'hospitalario', child: Text('Hospitalario / Clínico')),
                DropdownMenuItem(value: 'restaurante', child: Text('Restaurante / Alimentos')),
                DropdownMenuItem(value: 'industrial', child: Text('Industrial / Talleres')),
              ],
              onChanged: (v) => setState(() => _sector = v!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _textil,
              decoration: const InputDecoration(labelText: 'Tipo de Textil', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'algodon', child: Text('Algodón')),
                DropdownMenuItem(value: 'poliester', child: Text('Poliéster')),
                DropdownMenuItem(value: 'lino', child: Text('Lino fino')),
                DropdownMenuItem(value: 'quirurgico', child: Text('Textil Quirúrgico')),
              ],
              onChanged: (v) => setState(() => _textil = v!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _suciedad,
              decoration: const InputDecoration(labelText: 'Nivel de Suciedad', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'ligera', child: Text('Ligera')),
                DropdownMenuItem(value: 'media', child: Text('Media')),
                DropdownMenuItem(value: 'grasa', child: Text('Grasa / Aceites')),
                DropdownMenuItem(value: 'biologica', child: Text('Contaminación Biológica')),
              ],
              onChanged: (v) => setState(() => _suciedad = v!),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Servicio Express (< 12 hrs)'),
              subtitle: const Text('Aplica cargo prioritario del 20%'),
              value: _express,
              onChanged: (v) => setState(() => _express = v),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _cargando ? null : _solicitarRecomendacion,
              icon: _cargando
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.auto_awesome),
              label: Text(_cargando ? 'Analizando lote...' : 'Obtener Recomendación'),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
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
  State<ResultadoRecomendacionScreen> createState() => _ResultadoRecomendacionScreenState();
}

class _ResultadoRecomendacionScreenState extends State<ResultadoRecomendacionScreen> {
  bool _guardando = false;

  Future<void> _confirmarOrden() async {
    setState(() => _guardando = true);
    try {
      final ordenCreada = await ApiClient.post('/api/ordenes/', widget.entrada);
      if (!mounted) return;
      setState(() => _guardando = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ConfirmacionFolioScreen(orden: ordenCreada as Map<String, dynamic>),
        ),
      );
    } catch (e) {
      if (!mounted) return;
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
    final confianzaPct = ((res['confianza'] as num) * 100).toStringAsFixed(1);
    final ranking = (res['ranking_alternativas'] as List<dynamic>?) ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Resultado del Recomendador')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DECISIÓN FINAL RECOMENDADA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(
                      res['nombre_programa'],
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Chip(label: Text('Confianza ML: $confianzaPct%')),
                        Text(
                          '\$${res['costo_estimado']} MXN',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (corregido)
              Card(
                color: Colors.amber.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.rule, color: Colors.amber.shade900),
                          const SizedBox(width: 8),
                          Text(
                            'CORREGIDO POR REGLAS DE NEGOCIO',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber.shade900),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Sugerencia original del modelo: ${res['clase_predicha']}'),
                      const SizedBox(height: 4),
                      Text(res['motivo_correccion'], style: const TextStyle(fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            const Text('Ranking de Probabilidades del Modelo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            ...ranking.map((r) {
              final prob = (r['probabilidad'] as num).toDouble();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(r['clase']),
                        Text('${(prob * 100).toStringAsFixed(1)}%'),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(value: prob, minHeight: 8, borderRadius: BorderRadius.circular(4)),
                  ],
                ),
              );
            }),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardando ? null : _confirmarOrden,
              icon: _guardando
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.check_circle),
              label: const Text('Confirmar Orden y Generar Folio'),
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            ),
          ],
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
      appBar: AppBar(title: const Text('Orden Registrada')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 64),
                  const SizedBox(height: 16),
                  const Text('¡Lote registrado en planta!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SelectableText(
                      orden['folio'],
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Cliente: ${orden['cliente_nombre']}'),
                  Text('Programa asignado: ${orden['clase_final']}'),
                  Text('Total a cobrar: \$${orden['total_cobrar']} MXN'),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Volver al Inicio'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';

class SeguimientoScreen extends StatefulWidget {
  const SeguimientoScreen({super.key});

  @override
  State<SeguimientoScreen> createState() => _SeguimientoScreenState();
}

class _SeguimientoScreenState extends State<SeguimientoScreen> {
  final _folioCtrl = TextEditingController(text: 'LAV-2026-0002');
  Map<String, dynamic>? _ordenEncontrada;
  bool _cargando = false;
  String? _error;

  Future<void> _buscarFolio() async {
    final folio = _folioCtrl.text.trim();
    if (folio.isEmpty) return;

    setState(() {
      _cargando = true;
      _error = null;
      _ordenEncontrada = null;
    });

    try {
      final data = await ApiClient.get('/api/ordenes/$folio/');
      if (!mounted) return;
      setState(() {
        _ordenEncontrada = data as Map<String, dynamic>;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _cargando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Rastreo de Lote por Folio',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _folioCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Número de Folio',
                    hintText: 'Ej. LAV-2026-0001',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: _cargando ? null : _buscarFolio,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(18),
                ),
                child: const Icon(Icons.search),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_cargando) const Center(child: CircularProgressIndicator()),
          if (_error != null)
            Card(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _error!,
                  style: TextStyle(color: Colors.red.shade900),
                ),
              ),
            ),
          if (_ordenEncontrada != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _ordenEncontrada!['folio'],
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Chip(
                          label: Text(
                            _ordenEncontrada!['estado_proceso']
                                .toString()
                                .toUpperCase(),
                          ),
                          backgroundColor: Colors.teal.shade100,
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Text('Cliente: ${_ordenEncontrada!['cliente_nombre']}'),
                    Text(
                      'Peso: ${_ordenEncontrada!['peso_kg']} kg (${_ordenEncontrada!['sector_cliente']})',
                    ),
                    Text('Programa final: ${_ordenEncontrada!['clase_final']}'),
                    Text('Total: \$${_ordenEncontrada!['total_cobrar']} MXN'),
                    if (_ordenEncontrada!['corregido_por_reglas'] == true) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Nota sanitaria: ${_ordenEncontrada!['motivo_correccion']}',
                        style: TextStyle(
                          color: Colors.amber.shade900,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

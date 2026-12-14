import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';

class OperadorPlantaScreen extends StatefulWidget {
  const OperadorPlantaScreen({super.key});

  @override
  State<OperadorPlantaScreen> createState() => _OperadorPlantaScreenState();
}

class _OperadorPlantaScreenState extends State<OperadorPlantaScreen> {
  List<dynamic> _ordenes = [];
  String _filtroEstado = 'todos';
  bool _cargando = true;
  String? _error;

  static const Map<String, String> _estadosMap = {
    'recepcion': 'Recepción',
    'lavado': 'En Lavado',
    'secado': 'Secado',
    'listo_entrega': 'Listo Entrega',
    'entregado': 'Entregado',
  };

  @override
  void initState() {
    super.initState();
    _cargarOrdenes();
  }

  Future<void> _cargarOrdenes() async {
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

  Future<void> _mostrarDialogoGestion(Map<String, dynamic> orden) async {
    String estadoSeleccionado = orden['estado_proceso'].toString();
    final notasCtrl = TextEditingController(
      text: (orden['notas_planta'] ?? '').toString(),
    );
    bool guardando = false;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            return AlertDialog(
              title: Row(
                children: [
                  const Icon(
                    Icons.precision_manufacturing,
                    color: AppColors.hydroCyan,
                  ),
                  const SizedBox(width: 10),
                  Text('Control de Lote ${orden['folio']}'),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 420,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.borderSlate),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              orden['cliente_nombre'].toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Programa: ${orden['clase_final']} • ${orden['peso_kg']} kg',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Seleccionar etapa operativa:',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _estadosMap.entries.map((e) {
                          final sel = estadoSeleccionado == e.key;
                          return ChoiceChip(
                            label: Text(e.value),
                            selected: sel,
                            selectedColor: AppColors.hydroLight,
                            onSelected: (_) => setStateDialog(
                              () => estadoSeleccionado = e.key,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: notasCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Bitácora de máquina y dosificación',
                          hintText: 'Ej. Lavadora industrial #2, dosificación verificada a 75°C',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: guardando ? null : () => Navigator.pop(ctx),
                  child: const Text('Cancelar'),
                ),
                FilledButton.icon(
                  onPressed: guardando
                      ? null
                      : () async {
                          setStateDialog(() => guardando = true);
                          try {
                            await ApiClient.patch(
                              '/api/ordenes/${orden['folio']}/estado/',
                              {
                                'estado_proceso': estadoSeleccionado,
                                'notas_planta': notasCtrl.text.trim(),
                              },
                            );
                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                            }
                            _cargarOrdenes();
                          } catch (e) {
                            setStateDialog(() => guardando = false);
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
                  icon: const Icon(Icons.save_outlined),
                  label: Text(guardando ? 'Guardando...' : 'Actualizar Lote'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtradas = _filtroEstado == 'todos'
        ? _ordenes
        : _ordenes.where((o) => o['estado_proceso'] == _filtroEstado).toList();

    return Column(
      children: [
        Container(
          color: AppColors.surfaceWhite,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text('Todos (${_ordenes.length})'),
                        selected: _filtroEstado == 'todos',
                        onSelected: (_) =>
                            setState(() => _filtroEstado = 'todos'),
                      ),
                      const SizedBox(width: 8),
                      ..._estadosMap.entries.map((entry) {
                        final count = _ordenes
                            .where((o) => o['estado_proceso'] == entry.key)
                            .length;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text('${entry.value} ($count)'),
                            selected: _filtroEstado == entry.key,
                            onSelected: (_) =>
                                setState(() => _filtroEstado = entry.key),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Recargar cola',
                onPressed: _cargarOrdenes,
                icon: const Icon(Icons.refresh, color: AppColors.hydroCyan),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _cargando
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: _cargarOrdenes,
                  child: ListView.builder(
                    key: ValueKey<String>(_filtroEstado),
                    padding: const EdgeInsets.all(20),
                    itemCount: filtradas.length,
                    itemBuilder: (context, index) {
                      final o = filtradas[index] as Map<String, dynamic>;
                      final express = o['servicio_express'] == true;
                      final corregido = o['corregido_por_reglas'] == true;
                      final estado = o['estado_proceso'].toString();

                      return AnimatedEntrance(
                        index: index,
                        child: IndustrialCard(
                          margin: const EdgeInsets.only(bottom: 14),
                          borderColor: express
                              ? const Color(0xFFFDBA74)
                              : AppColors.borderSlate,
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
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  SectorBadge(
                                    sector: o['sector_cliente'].toString(),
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
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.bolt,
                                            size: 13,
                                            color: AppColors.thermalOrange,
                                          ),
                                          Text(
                                            'EXPRESS',
                                            style: TextStyle(
                                              color: AppColors.thermalOrange,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const Spacer(),
                                  EstadoLoteBadge(estado: estado),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '${o['cliente_nombre']} — ${o['clase_final']}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Peso: ${o['peso_kg']} kg • Textil: ${o['tipo_textil']} • Suciedad: ${o['nivel_suciedad']}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                              if (corregido)
                                Container(
                                  margin: const EdgeInsets.only(top: 10),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.sanitaryLight,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.health_and_safety,
                                        size: 16,
                                        color: AppColors.sanitaryAmber,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          o['motivo_correccion'].toString(),
                                          style: const TextStyle(
                                            color: Color(0xFF92400E),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 14),
                              EtapaStepperBar(estadoActual: estado),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  if ((o['notas_planta'] ?? '')
                                      .toString()
                                      .isNotEmpty)
                                    Expanded(
                                      child: Text(
                                        'Bitácora: ${o['notas_planta']}',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    )
                                  else
                                    const Spacer(),
                                  FilledButton.icon(
                                    onPressed: () => _mostrarDialogoGestion(o),
                                    icon: const Icon(Icons.tune, size: 17),
                                    label: const Text('Avanzar Etapa'),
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
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';

class MensajeChat {
  final bool esUsuario;
  final String texto;
  final String? intencion;
  final double? confianza;
  final String? accion;

  MensajeChat({
    required this.esUsuario,
    required this.texto,
    this.intencion,
    this.confianza,
    this.accion,
  });
}

class AsistenteScreen extends StatefulWidget {
  final VoidCallback onIrARecomendador;

  const AsistenteScreen({super.key, required this.onIrARecomendador});

  @override
  State<AsistenteScreen> createState() => _AsistenteScreenState();
}

class _AsistenteScreenState extends State<AsistenteScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _enviando = false;

  final List<MensajeChat> _mensajes = [
    MensajeChat(
      esUsuario: false,
      texto: '¡Hola! Soy tu asistente de Lavandería Industrial. Pregúntame por un folio, tarifas, reglas de lavado o pídeme cotizar un lote.',
      intencion: 'saludo',
    ),
  ];

  final List<String> _sugerencias = const [
    'Hola',
    'Estado de LAV-2026-0002',
    '¿Por qué me salió desinfección térmica?',
    '¿Cuánto cuesta el kilo?',
    'Quiero cotizar 30 kg de ropa',
    '¿Quién ganó el partido ayer?',
  ];

  Future<void> _enviarMensaje([String? textoPredefinido]) async {
    final texto = (textoPredefinido ?? _msgCtrl.text).trim();
    if (texto.isEmpty || _enviando) return;

    setState(() {
      _mensajes.add(MensajeChat(esUsuario: true, texto: texto));
      _enviando = true;
      if (textoPredefinido == null) _msgCtrl.clear();
    });
    _bajarScroll();

    try {
      final res = await ApiClient.post('/api/asistente/', {'mensaje': texto});
      if (!mounted) return;
      setState(() {
        _mensajes.add(
          MensajeChat(
            esUsuario: false,
            texto: res['respuesta'] ?? '',
            intencion: res['intencion'],
            confianza: (res['confianza'] as num?)?.toDouble(),
            accion: res['accion_sugerida'],
          ),
        );
        _enviando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _mensajes.add(
          MensajeChat(
            esUsuario: false,
            texto: e.toString().replaceFirst('Exception: ', ''),
            intencion: 'error_red',
          ),
        );
        _enviando = false;
      });
    }
    _bajarScroll();
  }

  void _bajarScroll() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 50,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            scrollDirection: Axis.horizontal,
            itemCount: _sugerencias.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              return ActionChip(
                label: Text(
                  _sugerencias[idx],
                  style: const TextStyle(fontSize: 12),
                ),
                onPressed: () => _enviarMensaje(_sugerencias[idx]),
              );
            },
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            controller: _scrollCtrl,
            padding: const EdgeInsets.all(16),
            itemCount: _mensajes.length,
            itemBuilder: (context, index) {
              final m = _mensajes[index];
              return Align(
                alignment: m.esUsuario
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 460),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: m.esUsuario
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!m.esUsuario && m.intencion != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            'Intención: ${m.intencion}${m.confianza != null ? ' (${(m.confianza! * 100).toStringAsFixed(0)}%)' : ''}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      Text(
                        m.texto,
                        style: TextStyle(
                          color: m.esUsuario ? Colors.white : Colors.black87,
                          fontSize: 15,
                        ),
                      ),
                      if (m.accion == 'abrir_recomendador') ...[
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: widget.onIrARecomendador,
                          icon: const Icon(Icons.auto_awesome, size: 18),
                          label: const Text('Ir al Recomendador Oficial'),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (_enviando)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: LinearProgressIndicator(),
          ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _msgCtrl,
                  decoration: InputDecoration(
                    hintText:
                        'Escribe tu consulta (ej. estado de LAV-2026-0001)...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onSubmitted: (_) => _enviarMensaje(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _enviando ? null : () => _enviarMensaje(),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
                child: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

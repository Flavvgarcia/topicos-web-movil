import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';

class ConfigUrlDialog extends StatefulWidget {
  const ConfigUrlDialog({super.key});

  @override
  State<ConfigUrlDialog> createState() => _ConfigUrlDialogState();
}

class _ConfigUrlDialogState extends State<ConfigUrlDialog> {
  final _controller = TextEditingController();
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarUrl();
  }

  Future<void> _cargarUrl() async {
    final url = await ApiClient.getBaseUrl();
    if (!mounted) return;
    setState(() {
      _controller.text = url;
      _cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Configurar URL del Servidor'),
      content: _cargando
          ? const SizedBox(
              height: 60,
              child: Center(child: CircularProgressIndicator()),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    labelText: 'URL Base Django',
                    border: OutlineInputBorder(),
                    hintText: 'http://127.0.0.1:8000',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('Windows / Web'),
                      onPressed: () =>
                          _controller.text = 'http://127.0.0.1:8000',
                    ),
                    ActionChip(
                      label: const Text('Emulador Android'),
                      onPressed: () =>
                          _controller.text = 'http://10.0.2.2:8000',
                    ),
                  ],
                ),
              ],
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () async {
            await ApiClient.setBaseUrl(_controller.text);
            if (context.mounted) {
              Navigator.pop(context, true);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('URL actualizada: ${_controller.text}')),
              );
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

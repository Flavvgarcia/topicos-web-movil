import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../configuracion/config_dialog.dart';

class LoginScreen extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>> onAutenticado;

  const LoginScreen({super.key, required this.onAutenticado});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController(text: 'admin@lavanderia.mx');
  final _passCtrl = TextEditingController(text: 'Admin1234!');
  final _nombreCtrl = TextEditingController();
  final _empresaCtrl = TextEditingController();

  bool _modoRegistro = false;
  bool _cargando = false;
  bool _ocultarPass = true;
  String _sectorDefault = 'hoteleria';

  Future<void> _enviarFormulario() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _cargando = true);

    try {
      final dynamic data;
      if (_modoRegistro) {
        data = await ApiClient.post('/api/auth/registro/', {
          'email': _emailCtrl.text.trim(),
          'password': _passCtrl.text,
          'nombre': _nombreCtrl.text.trim(),
          'empresa_nombre': _empresaCtrl.text.trim(),
          'sector_default': _sectorDefault,
        });
      } else {
        data = await ApiClient.post('/api/auth/login/', {
          'email': _emailCtrl.text.trim(),
          'password': _passCtrl.text,
        });
      }

      final mapa = data as Map<String, dynamic>;
      await ApiClient.guardarSesion(mapa);
      if (!mounted) {
        return;
      }
      setState(() => _cargando = false);
      widget.onAutenticado(mapa['usuario'] as Map<String, dynamic>);
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _cargando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  void _rellenarDemo(String email, String pass) {
    setState(() {
      _modoRegistro = false;
      _emailCtrl.text = email;
      _passCtrl.text = pass;
    });
  }

  Widget _featureBullet(int index, IconData icon, String title, String desc) {
    return AnimatedEntrance(
      index: index,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(255, 255, 255, 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF7DD3FC), size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    desc,
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandPanel(bool compacto) {
    return WaveBackground(
      padding: EdgeInsets.all(compacto ? 24 : 44),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: compacto
            ? MainAxisAlignment.start
            : MainAxisAlignment.center,
        children: [
          Row(
            children: [
              HydroDrumLogo(size: compacto ? 46 : 56),
              const SizedBox(width: 14),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'HYDROCLEAN OS',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    'Planta Industrial & Sanitización B2B',
                    style: TextStyle(
                      color: Color(0xFF7DD3FC),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (!compacto) ...[
            const SizedBox(height: 38),
            const AnimatedEntrance(
              index: 1,
              child: Text(
                'Control inteligente de lavado textil a gran escala.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 14),
            const AnimatedEntrance(
              index: 2,
              child: Text(
                'Optimiza temperatura, dosificación química y tiempos de ciclo con Machine Learning y reglas sanitarias certificadas.',
                style: TextStyle(
                  color: Color(0xFFE2E8F0),
                  fontSize: 14.5,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 34),
            _featureBullet(
              3,
              Icons.auto_awesome,
              'Recomendador de Ciclos con IA',
              'Clasificación automática según sector, fibra textil y carga biológica.',
            ),
            _featureBullet(
              4,
              Icons.qr_code_2,
              'Trazabilidad en Tiempo Real',
              'Seguimiento de lotes desde recepción y pesaje hasta entrega en clínica u hotel.',
            ),
            _featureBullet(
              5,
              Icons.shield_outlined,
              'Protocolos Sanitarios Activos',
              'Desinfección térmica obligatoria para textiles hospitalarios y contaminados.',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAuthForm() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: AnimatedEntrance(
            index: 1,
            child: IndustrialCard(
              interactive: false,
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            child: Align(
                              key: ValueKey<bool>(_modoRegistro),
                              alignment: Alignment.centerLeft,
                              child: Text(
                                _modoRegistro
                                    ? 'Alta de Empresa B2B'
                                    : 'Acceso Operativo',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Configurar URL de API',
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (_) => const ConfigUrlDialog(),
                            );
                          },
                          icon: const Icon(
                            Icons.settings_outlined,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _modoRegistro
                          ? 'Registra tu organización para cotizar lotes y consultar folios.'
                          : 'Ingresa con tus credenciales asignadas en planta.',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          label: Text('Iniciar Sesión'),
                          icon: Icon(Icons.login, size: 18),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text('Registrar Empresa'),
                          icon: Icon(Icons.business, size: 18),
                        ),
                      ],
                      selected: {_modoRegistro},
                      onSelectionChanged: (sel) =>
                          setState(() => _modoRegistro = sel.first),
                    ),
                    const SizedBox(height: 20),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeInOutCubic,
                      child: _modoRegistro
                          ? Column(
                              children: [
                                TextFormField(
                                  controller: _nombreCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Nombre del responsable',
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                  validator: (v) =>
                                      (_modoRegistro &&
                                          (v == null || v.trim().isEmpty))
                                      ? 'Ingresa tu nombre'
                                      : null,
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _empresaCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Empresa / Clínica / Hotel',
                                    prefixIcon: Icon(Icons.apartment_outlined),
                                  ),
                                  validator: (v) =>
                                      (_modoRegistro &&
                                          (v == null || v.trim().isEmpty))
                                      ? 'Ingresa el nombre de la empresa'
                                      : null,
                                ),
                                const SizedBox(height: 14),
                                DropdownButtonFormField<String>(
                                  initialValue: _sectorDefault,
                                  decoration: const InputDecoration(
                                    labelText: 'Sector operativo',
                                    prefixIcon: Icon(Icons.category_outlined),
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'hoteleria',
                                      child: Text('Hotelería y Blancos'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'hospitalario',
                                      child: Text('Hospitalario / Clínico'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'restaurante',
                                      child: Text('Restaurante / Alimentos'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'industrial',
                                      child: Text('Industrial / Talleres'),
                                    ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => _sectorDefault = v!),
                                ),
                                const SizedBox(height: 14),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Correo institucional',
                        prefixIcon: Icon(Icons.alternate_email),
                      ),
                      validator: (v) => (v == null || !v.contains('@'))
                          ? 'Ingresa un correo válido'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passCtrl,
                      obscureText: _ocultarPass,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _ocultarPass
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () =>
                              setState(() => _ocultarPass = !_ocultarPass),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Mínimo 6 caracteres'
                          : null,
                    ),
                    const SizedBox(height: 22),
                    FilledButton.icon(
                      onPressed: _cargando ? null : _enviarFormulario,
                      icon: _cargando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              _modoRegistro
                                  ? Icons.check_circle_outline
                                  : Icons.arrow_forward,
                            ),
                      label: Text(
                        _modoRegistro
                            ? 'Crear Cuenta B2B'
                            : 'Ingresar a Planta',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.navyDark,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                    if (!_modoRegistro) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 18),
                        child: Row(
                          children: [
                            Expanded(child: Divider()),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                'ACCESO RÁPIDO DEMO',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            Expanded(child: Divider()),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _DemoRoleButton(
                              label: 'Admin',
                              icon: Icons.admin_panel_settings_outlined,
                              onTap: () => _rellenarDemo(
                                'admin@lavanderia.mx',
                                'Admin1234!',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _DemoRoleButton(
                              label: 'Operador',
                              icon: Icons.precision_manufacturing_outlined,
                              onTap: () => _rellenarDemo(
                                'operador@lavanderia.mx',
                                'Operador1234!',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _DemoRoleButton(
                              label: 'Cliente',
                              icon: Icons.business_center_outlined,
                              onTap: () => _rellenarDemo(
                                'cliente@lavanderia.mx',
                                'Cliente1234!',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 900) {
            return Row(
              children: [
                Expanded(flex: 5, child: _buildBrandPanel(false)),
                Expanded(flex: 6, child: _buildAuthForm()),
              ],
            );
          }
          return Column(
            children: [
              _buildBrandPanel(true),
              Expanded(child: _buildAuthForm()),
            ],
          );
        },
      ),
    );
  }
}

class _DemoRoleButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _DemoRoleButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_DemoRoleButton> createState() => _DemoRoleButtonState();
}

class _DemoRoleButtonState extends State<_DemoRoleButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.hydroLight : AppColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _hovered ? AppColors.hydroCyan : AppColors.borderSlate,
            ),
          ),
          child: Column(
            children: [
              Icon(widget.icon, size: 18, color: AppColors.hydroCyan),
              const SizedBox(height: 4),
              Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

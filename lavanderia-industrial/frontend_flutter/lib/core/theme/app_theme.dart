import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

class AppColors {
  static const Color navyDark = Color(0xFF0B1F3A);
  static const Color navyMid = Color(0xFF132E52);
  static const Color hydroCyan = Color(0xFF0284C7);
  static const Color hydroLight = Color(0xFFE0F2FE);
  static const Color sterileTeal = Color(0xFF0D9488);
  static const Color sterileLight = Color(0xFFCCFBF1);
  static const Color thermalOrange = Color(0xFFEA580C);
  static const Color thermalLight = Color(0xFFFFEDD5);
  static const Color sanitaryAmber = Color(0xFFD97706);
  static const Color sanitaryLight = Color(0xFFFEF3C7);
  static const Color canvasBg = Color(0xFFF1F5F9);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF8FAFC);
  static const Color borderSlate = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
}

class AppTheme {
  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.hydroCyan,
      primary: AppColors.navyDark,
      secondary: AppColors.hydroCyan,
      tertiary: AppColors.sterileTeal,
      surface: AppColors.surfaceWhite,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.canvasBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceSubtle,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderSlate),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderSlate),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.hydroCyan, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.hydroCyan,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navyDark,
          side: const BorderSide(color: AppColors.borderSlate, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderSlate,
        thickness: 1,
      ),
    );
  }
}

/// Tambor de lavadora industrial animado con burbujas en orbita
class HydroDrumLogo extends StatefulWidget {
  final double size;

  const HydroDrumLogo({super.key, this.size = 48});

  @override
  State<HydroDrumLogo> createState() => _HydroDrumLogoState();
}

class _HydroDrumLogoState extends State<HydroDrumLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _HydroDrumPainter(progress: _controller.value),
          );
        },
      ),
    );
  }
}

class _HydroDrumPainter extends CustomPainter {
  final double progress;

  _HydroDrumPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.hydroCyan, Color(0xFF0369A1)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Radius.circular(size.width * 0.28),
      ),
      bgPaint,
    );

    final ringPaint = Paint()
      ..color = const Color.fromRGBO(255, 255, 255, 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.055
      ..strokeCap = StrokeCap.round;

    final drumRadius = radius * 0.64;
    final startAngle = progress * 2 * math.pi;
    for (int i = 0; i < 3; i++) {
      final arcStart = startAngle + (i * 2 * math.pi / 3);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: drumRadius),
        arcStart,
        math.pi / 2.4,
        false,
        ringPaint,
      );
    }

    final bubblePaint = Paint()..color = const Color(0xFFBAE6FD);
    for (int i = 0; i < 3; i++) {
      final angle = -startAngle * 1.4 + (i * 2 * math.pi / 3);
      final orbit = drumRadius * 0.56;
      final bx = center.dx + math.cos(angle) * orbit;
      final by = center.dy + math.sin(angle) * orbit;
      canvas.drawCircle(
        Offset(bx, by),
        size.width * (0.045 + i * 0.01),
        bubblePaint,
      );
    }

    final corePaint = Paint()..color = Colors.white;
    canvas.drawCircle(center, size.width * 0.09, corePaint);
  }

  @override
  bool shouldRepaint(covariant _HydroDrumPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Fondo con ondas hidrodinamicas animadas para cabeceras y marca
class WaveBackground extends StatefulWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry padding;

  const WaveBackground({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding = const EdgeInsets.all(24),
  });

  @override
  State<WaveBackground> createState() => _WaveBackgroundState();
}

class _WaveBackgroundState extends State<WaveBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final br = widget.borderRadius ?? BorderRadius.zero;
    return ClipRRect(
      borderRadius: br,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.navyDark,
                    AppColors.navyMid,
                    Color(0xFF0369A1),
                  ],
                ),
              ),
              child: AnimatedBuilder(
                animation: _waveCtrl,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _HydroWavePainter(
                      phase: _waveCtrl.value * 2 * math.pi,
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(padding: widget.padding, child: widget.child),
        ],
      ),
    );
  }
}

class _HydroWavePainter extends CustomPainter {
  final double phase;

  _HydroWavePainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final wave1 = Paint()..color = const Color.fromRGBO(56, 189, 248, 0.11);
    final wave2 = Paint()..color = const Color.fromRGBO(13, 148, 136, 0.12);

    final path1 = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 8) {
      final y =
          size.height * 0.78 +
          math.sin((x / size.width * 2 * math.pi) + phase) * 14;
      path1.lineTo(x, y);
    }
    path1
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path1, wave1);

    final path2 = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 8) {
      final y =
          size.height * 0.85 +
          math.cos((x / size.width * 2 * math.pi) - phase * 0.8) * 11;
      path2.lineTo(x, y);
    }
    path2
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path2, wave2);
  }

  @override
  bool shouldRepaint(covariant _HydroWavePainter oldDelegate) =>
      oldDelegate.phase != phase;
}

/// Entrada escalonada (Fade + SlideUp) para tarjetas y listas
class AnimatedEntrance extends StatefulWidget {
  final Widget child;
  final int index;

  const AnimatedEntrance({super.key, required this.child, this.index = 0});

  @override
  State<AnimatedEntrance> createState() => _AnimatedEntranceState();
}

class _AnimatedEntranceState extends State<AnimatedEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    final delayMs = (widget.index * 55).clamp(0, 440);
    _timer = Timer(Duration(milliseconds: delayMs), () {
      if (mounted) {
        _ctrl.forward();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Punto indicador con onda expansiva en vivo
class PulsingStatusDot extends StatefulWidget {
  final Color color;
  final double size;
  final bool active;

  const PulsingStatusDot({
    super.key,
    required this.color,
    this.size = 8,
    this.active = true,
  });

  @override
  State<PulsingStatusDot> createState() => _PulsingStatusDotState();
}

class _PulsingStatusDotState extends State<PulsingStatusDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.active) {
      _ctrl.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant PulsingStatusDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!widget.active && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) {
      return Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      );
    }

    return SizedBox(
      width: widget.size * 2.1,
      height: widget.size * 2.1,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final scale = 1.0 + (_ctrl.value * 1.1);
          final alpha = (1.0 - _ctrl.value) * 0.55;
          return Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: scale,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.fromRGBO(
                      (widget.color.r * 255).round(),
                      (widget.color.g * 255).round(),
                      (widget.color.b * 255).round(),
                      alpha,
                    ),
                  ),
                ),
              ),
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Contador numerico animado para KPIs y totales
class AnimatedCounterText extends StatelessWidget {
  final double value;
  final String prefix;
  final String suffix;
  final int decimals;
  final TextStyle? style;

  const AnimatedCounterText({
    super.key,
    required this.value,
    this.prefix = '',
    this.suffix = '',
    this.decimals = 0,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: const Duration(milliseconds: 850),
      curve: Curves.easeOutCubic,
      builder: (context, val, _) {
        final formatted = decimals > 0
            ? val.toStringAsFixed(decimals)
            : val.round().toString();
        return Text('$prefix$formatted$suffix', style: style);
      },
    );
  }
}

/// Tarjeta industrial con elevacion y brillo al pasar el cursor
class IndustrialCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final bool interactive;
  final VoidCallback? onTap;

  const IndustrialCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin,
    this.color,
    this.borderColor,
    this.interactive = true,
    this.onTap,
  });

  @override
  State<IndustrialCard> createState() => _IndustrialCardState();
}

class _IndustrialCardState extends State<IndustrialCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final activeHover = widget.interactive && _hovered;
    final effectiveBorder = activeHover
        ? AppColors.hydroCyan
        : (widget.borderColor ?? AppColors.borderSlate);

    final cardContent = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      margin: widget.margin,
      transform: Matrix4.translationValues(0, activeHover ? -3.0 : 0.0, 0),
      decoration: BoxDecoration(
        color: widget.color ?? AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: effectiveBorder,
          width: activeHover ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: activeHover
                ? const Color.fromRGBO(2, 132, 199, 0.14)
                : const Color.fromRGBO(15, 23, 42, 0.04),
            blurRadius: activeHover ? 18 : 12,
            offset: Offset(0, activeHover ? 8 : 4),
          ),
        ],
      ),
      child: Padding(padding: widget.padding, child: widget.child),
    );

    return MouseRegion(
      onEnter: widget.interactive
          ? (_) => setState(() => _hovered = true)
          : null,
      onExit: widget.interactive
          ? (_) => setState(() => _hovered = false)
          : null,
      child: widget.onTap != null
          ? GestureDetector(onTap: widget.onTap, child: cardContent)
          : cardContent,
    );
  }
}

class EstadoLoteBadge extends StatelessWidget {
  final String estado;

  const EstadoLoteBadge({super.key, required this.estado});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String texto;
    bool enProceso = false;

    switch (estado) {
      case 'recepcion':
        bg = const Color(0xFFE2E8F0);
        fg = const Color(0xFF334155);
        texto = 'Recepción y Pesaje';
        break;
      case 'lavado':
        bg = AppColors.hydroLight;
        fg = const Color(0xFF0369A1);
        texto = 'En Lavado';
        enProceso = true;
        break;
      case 'secado':
        bg = AppColors.thermalLight;
        fg = const Color(0xFFC2410C);
        texto = 'Secado y Planchado';
        enProceso = true;
        break;
      case 'listo_entrega':
        bg = AppColors.sterileLight;
        fg = const Color(0xFF0F766E);
        texto = 'Listo para Entrega';
        enProceso = true;
        break;
      case 'entregado':
        bg = const Color(0xFFDCFCE7);
        fg = const Color(0xFF15803D);
        texto = 'Entregado';
        break;
      default:
        bg = const Color(0xFFF1F5F9);
        fg = AppColors.textSecondary;
        texto = estado.toUpperCase();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PulsingStatusDot(color: fg, size: 7, active: enProceso),
          const SizedBox(width: 6),
          Text(
            texto,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class EtapaStepperBar extends StatelessWidget {
  final String estadoActual;

  const EtapaStepperBar({super.key, required this.estadoActual});

  int _pasoActual() {
    switch (estadoActual) {
      case 'recepcion':
        return 0;
      case 'lavado':
        return 1;
      case 'secado':
        return 2;
      case 'listo_entrega':
      case 'entregado':
        return 3;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final paso = _pasoActual();
    final etapas = [
      ('Recepción', Icons.scale_outlined),
      ('Lavado', Icons.local_laundry_service_outlined),
      ('Secado', Icons.whatshot_outlined),
      (
        estadoActual == 'entregado' ? 'Entregado' : 'Listo',
        Icons.local_shipping_outlined,
      ),
    ];

    return Row(
      children: List.generate(etapas.length * 2 - 1, (index) {
        if (index.isOdd) {
          final lineaIndex = index ~/ 2;
          final activa = lineaIndex < paso;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeInOutCubic,
              height: 3.5,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: activa ? AppColors.sterileTeal : AppColors.borderSlate,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }

        final etapaIdx = index ~/ 2;
        final completada = etapaIdx < paso;
        final enCurso = etapaIdx == paso;
        final color = completada
            ? AppColors.sterileTeal
            : (enCurso ? AppColors.hydroCyan : const Color(0xFF94A3B8));

        return Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutBack,
              width: enCurso ? 34 : 30,
              height: enCurso ? 34 : 30,
              decoration: BoxDecoration(
                color: completada
                    ? AppColors.sterileTeal
                    : (enCurso
                          ? AppColors.hydroLight
                          : AppColors.surfaceSubtle),
                shape: BoxShape.circle,
                border: Border.all(color: color, width: enCurso ? 2.2 : 1.2),
                boxShadow: enCurso
                    ? const [
                        BoxShadow(
                          color: Color.fromRGBO(2, 132, 199, 0.25),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                completada ? Icons.check : etapas[etapaIdx].$2,
                size: 15,
                color: completada ? Colors.white : color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              etapas[etapaIdx].$1,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: enCurso || completada
                    ? FontWeight.w700
                    : FontWeight.w500,
                color: enCurso || completada
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
          ],
        );
      }),
    );
  }
}

class SectorBadge extends StatelessWidget {
  final String sector;

  const SectorBadge({super.key, required this.sector});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    String label;
    switch (sector) {
      case 'hospitalario':
        icon = Icons.local_hospital_outlined;
        label = 'Hospitalario';
        break;
      case 'hoteleria':
        icon = Icons.king_bed_outlined;
        label = 'Hotelería';
        break;
      case 'restaurante':
        icon = Icons.restaurant_outlined;
        label = 'Restaurante';
        break;
      case 'industrial':
        icon = Icons.precision_manufacturing_outlined;
        label = 'Industrial';
        break;
      default:
        icon = Icons.business_outlined;
        label = sector;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderSlate),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.navyDark),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.navyDark,
            ),
          ),
        ],
      ),
    );
  }
}

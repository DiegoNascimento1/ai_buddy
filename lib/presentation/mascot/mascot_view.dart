import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'mascot_painter.dart';

/// Mascote animado: flutua e "respira" sempre, pisca de vez em quando, dá um
/// pulinho quando [waveTick] muda e mexe a boca enquanto [talking] for `true`.
class MascotView extends StatefulWidget {
  const MascotView({
    super.key,
    this.size = 150,
    this.talking = false,
    this.waveTick = 0,
    this.onTap,
    this.onDoubleTap,
    this.onPanStart,
  });

  /// Largura/altura do quadro, em px lógicos.
  final double size;
  final bool talking;

  /// Incremente para disparar uma saudação.
  final int waveTick;
  final VoidCallback? onTap;

  /// Mostrar/esconder os botões laterais.
  final VoidCallback? onDoubleTap;

  /// Arrastar a janela no desktop.
  final GestureDragStartCallback? onPanStart;

  @override
  State<MascotView> createState() => _MascotViewState();
}

class _MascotViewState extends State<MascotView> with TickerProviderStateMixin {
  late final AnimationController _idle = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))
    ..repeat(reverse: true);
  late final AnimationController _greet = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final AnimationController _talk = AnimationController(vsync: this, duration: const Duration(milliseconds: 340));
  late final AnimationController _blink = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200))
    ..repeat();

  @override
  void initState() {
    super.initState();
    if (widget.talking) _talk.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant MascotView old) {
    super.didUpdateWidget(old);
    if (widget.waveTick != old.waveTick) _greet.forward(from: 0);
    if (widget.talking != old.talking) {
      if (widget.talking) {
        _talk.repeat(reverse: true);
      } else {
        _talk
          ..stop()
          ..value = 0;
      }
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _greet.dispose();
    _talk.dispose();
    _blink.dispose();
    super.dispose();
  }

  /// Piscada rápida no fim de cada ciclo de [_blink].
  double get _blinkAmount {
    final v = _blink.value;
    if (v < 0.94) return 0;
    return math.sin((v - 0.94) / 0.06 * math.pi);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Mascote AI Buddy',
      button: widget.onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onDoubleTap: widget.onDoubleTap,
        onPanStart: widget.onPanStart,
        child: SizedBox.square(
          dimension: widget.size,
          child: AnimatedBuilder(
            animation: Listenable.merge([_idle, _greet, _talk, _blink]),
            builder: (context, _) {
              final t = Curves.easeInOut.transform(_idle.value);
              final greeting = _greet.isAnimating;
              final bobY = -6.0 * t; // flutuação
              final breathe = 1.0 + 0.02 * t; // respiração
              final greetY = greeting ? -16.0 * math.sin(_greet.value * math.pi) : 0.0; // pulinho
              final tilt = greeting ? 0.10 * math.sin(_greet.value * math.pi * 3) : 0.0; // balanço
              final talkBob = widget.talking ? -3.0 * math.sin(_talk.value * 2 * math.pi) : 0.0;
              return Transform.translate(
                offset: Offset(0, bobY + greetY + talkBob),
                child: Transform.rotate(
                  angle: tilt,
                  alignment: Alignment.bottomCenter,
                  child: Transform.scale(
                    scale: breathe,
                    alignment: Alignment.bottomCenter,
                    child: CustomPaint(
                      size: Size.square(widget.size),
                      painter: MascotPainter(mouthOpen: widget.talking ? _talk.value : 0, blink: _blinkAmount),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

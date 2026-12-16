import 'dart:ui';

import 'package:ai_buddy/infrastructure/window/window_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const screenA = Rect.fromLTWH(0, 0, 1920, 1080);
  const screenB = Rect.fromLTWH(1920, 0, 1280, 1024);

  test('anchorBottomRight mantém o canto inferior direito', () {
    final r = WindowGeometry.anchorBottomRight(const Rect.fromLTWH(1700, 850, 176, 190), const Size(392, 560));
    expect(r.right, 1876);
    expect(r.bottom, 1040);
    expect(r.size, const Size(392, 560));
  });

  test('alignBottomRight encosta no canto inferior direito da área útil', () {
    const workArea = Rect.fromLTWH(1920, 0, 2560, 1400); // 2º monitor, barra de 40 px embaixo
    expect(WindowGeometry.alignBottomRight(const Size(176, 190), workArea), const Rect.fromLTWH(4304, 1210, 176, 190));
  });

  test('pickScreen escolhe o monitor que contém o centro', () {
    const r = Rect.fromLTWH(2000, 100, 100, 100);
    expect(WindowGeometry.pickScreen(r, const [screenA, screenB], screenA), screenB);
    expect(
      WindowGeometry.pickScreen(const Rect.fromLTWH(-500, -500, 10, 10), const [screenA, screenB], screenA),
      screenA,
    );
  });

  test('clampInto empurra a janela para dentro da tela', () {
    expect(
      WindowGeometry.clampInto(const Rect.fromLTWH(1800, 900, 392, 560), screenA),
      const Rect.fromLTWH(1528, 520, 392, 560),
    );
    expect(
      WindowGeometry.clampInto(const Rect.fromLTWH(-50, -20, 100, 100), screenA),
      const Rect.fromLTWH(0, 0, 100, 100),
    );
  });
}

import 'package:material_ui/material_ui.dart';

/// Paleta quente (argila/papel) do AI Buddy.
abstract final class AppColors {
  static const clay = Color(0xFFD97757);
  static const clayDark = Color(0xFFBE5D42);
  static const clayLight = Color(0xFFE8957B);
  static const paper = Color(0xFFF4F1EA);
  static const ivory = Color(0xFFFBF9F5);
  static const ink = Color(0xFF2B2A28);
  static const inkSoft = Color(0xFF6B6862);
  static const spark = Color(0xFFF2B544);
  static const status = Color(0xFF7BA98C);
  static const cheek = Color(0xFFFF9678);
  static const mouthOpen = Color(0xFF7A3B2C);
  static const shadow = Color(0xFF281C12);
}

/// Tipografia: Nunito (títulos, arredondada) + Inter (corpo).
///
/// As fontes vão embutidas em `assets/fonts/` (licença OFL) — nada é baixado
/// em tempo de execução. São fontes variáveis: o peso é aplicado também pelo
/// eixo `wght`.
abstract final class AppText {
  static const _display = 'Nunito';
  static const _body = 'Inter';

  static TextStyle display(
    double size, {
    FontWeight weight = FontWeight.w800,
    Color color = AppColors.ink,
    double? height,
  }) => _style(_display, size, weight, color, height);

  static TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double? height,
  }) => _style(_body, size, weight, color, height);

  static TextStyle _style(String family, double size, FontWeight weight, Color color, double? height) => TextStyle(
    fontFamily: family,
    fontSize: size,
    fontWeight: weight,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
    color: color,
    height: height,
  );
}

const kRadius = 18.0;

final kCardShadow = [
  BoxShadow(color: AppColors.shadow.withValues(alpha: 0.30), blurRadius: 34, offset: const Offset(0, 14)),
  BoxShadow(color: AppColors.shadow.withValues(alpha: 0.18), blurRadius: 10, offset: const Offset(0, 3)),
];

ThemeData buildAppTheme({required Color background}) => ThemeData(
  useMaterial3: true,
  colorSchemeSeed: AppColors.clay,
  scaffoldBackgroundColor: background,
  fontFamily: 'Inter',
);

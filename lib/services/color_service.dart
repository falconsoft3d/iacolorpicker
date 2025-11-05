import 'package:flutter/material.dart';
import 'dart:math';

class ColorService {
  /// Convierte un color a formato hexadecimal
  String toHex(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
  }

  /// Convierte un color a formato RGB
  String toRGB(Color color) {
    return 'rgb(${color.red}, ${color.green}, ${color.blue})';
  }

  /// Convierte un color a formato RGBA
  String toRGBA(Color color) {
    return 'rgba(${color.red}, ${color.green}, ${color.blue}, ${(color.alpha / 255).toStringAsFixed(2)})';
  }

  /// Convierte un color a formato HSL
  String toHSL(Color color) {
    final hsl = _rgbToHsl(color.red, color.green, color.blue);
    return 'hsl(${hsl[0].round()}, ${(hsl[1] * 100).round()}%, ${(hsl[2] * 100).round()}%)';
  }

  /// Convierte un color a formato HSV
  String toHSV(Color color) {
    final hsv = HSVColor.fromColor(color);
    return 'hsv(${hsv.hue.round()}, ${(hsv.saturation * 100).round()}%, ${(hsv.value * 100).round()}%)';
  }

  /// Convierte RGB a HSL
  List<double> _rgbToHsl(int r, int g, int b) {
    final rNorm = r / 255.0;
    final gNorm = g / 255.0;
    final bNorm = b / 255.0;

    final max = [rNorm, gNorm, bNorm].reduce((a, b) => a > b ? a : b);
    final min = [rNorm, gNorm, bNorm].reduce((a, b) => a < b ? a : b);

    double h, s, l;
    l = (max + min) / 2;

    if (max == min) {
      h = s = 0; // Achromatic
    } else {
      final d = max - min;
      s = l > 0.5 ? d / (2 - max - min) : d / (max + min);

      if (max == rNorm) {
        h = (gNorm - bNorm) / d + (gNorm < bNorm ? 6 : 0);
      } else if (max == gNorm) {
        h = (bNorm - rNorm) / d + 2;
      } else {
        h = (rNorm - gNorm) / d + 4;
      }
      h /= 6;
    }

    return [h * 360, s, l];
  }

  /// Genera un color aleatorio
  Color generateRandomColor() {
    final random = Random();
    return Color.fromARGB(
      255,
      random.nextInt(256),
      random.nextInt(256),
      random.nextInt(256),
    );
  }

  /// Calcula el color de contraste (blanco o negro) para el texto
  Color getContrastColor(Color backgroundColor) {
    // Calcular la luminancia del color de fondo
    final luminance = _calculateLuminance(backgroundColor);
    
    // Retornar blanco para fondos oscuros, negro para fondos claros
    return luminance > 0.5 ? Colors.black : Colors.white;
  }

  /// Calcula la luminancia de un color
  double _calculateLuminance(Color color) {
    final r = color.red / 255.0;
    final g = color.green / 255.0;
    final b = color.blue / 255.0;

    return 0.299 * r + 0.587 * g + 0.114 * b;
  }

  /// Convierte hexadecimal a Color
  Color hexToColor(String hex) {
    final hexColor = hex.replaceAll('#', '');
    return Color(int.parse('FF$hexColor', radix: 16));
  }

  /// Obtiene colores similares/paleta
  List<Color> getSimilarColors(Color baseColor, {int count = 5}) {
    final hsv = HSVColor.fromColor(baseColor);
    final colors = <Color>[];

    for (int i = 0; i < count; i++) {
      final newHue = (hsv.hue + (i * 30)) % 360;
      final newColor = HSVColor.fromAHSV(
        hsv.alpha,
        newHue,
        hsv.saturation,
        hsv.value,
      ).toColor();
      colors.add(newColor);
    }

    return colors;
  }

  /// Obtiene información completa del color
  Map<String, String> getColorInfo(Color color) {
    return {
      'hex': toHex(color),
      'rgb': toRGB(color),
      'rgba': toRGBA(color),
      'hsl': toHSL(color),
      'hsv': toHSV(color),
      'red': color.red.toString(),
      'green': color.green.toString(),
      'blue': color.blue.toString(),
      'alpha': color.alpha.toString(),
    };
  }
}
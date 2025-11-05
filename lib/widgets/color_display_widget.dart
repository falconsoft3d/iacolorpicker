import 'package:flutter/material.dart';
import '../services/color_service.dart';

class ColorDisplayWidget extends StatelessWidget {
  final Color color;
  final bool isPaused;
  final VoidCallback onCopyHex;
  final VoidCallback onCopyRGB;
  final VoidCallback onCopyHSL;

  const ColorDisplayWidget({
    super.key,
    required this.color,
    required this.isPaused,
    required this.onCopyHex,
    required this.onCopyRGB,
    required this.onCopyHSL,
  });

  @override
  Widget build(BuildContext context) {
    final colorService = ColorService();
    final textColor = colorService.getContrastColor(color);

    return Card(
      elevation: 8,
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Stack(
          children: [
            // Indicador de pausa
            if (isPaused)
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.pause, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'PAUSADO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Información del color
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    colorService.toHex(color),
                    style: TextStyle(
                      color: textColor,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    colorService.toRGB(color),
                    style: TextStyle(
                      color: textColor.withOpacity(0.8),
                      fontSize: 16,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    colorService.toHSL(color),
                    style: TextStyle(
                      color: textColor.withOpacity(0.8),
                      fontSize: 16,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),

            // Botones de copia
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CopyButton(
                    label: 'HEX',
                    onPressed: onCopyHex,
                    backgroundColor: textColor.withOpacity(0.1),
                    textColor: textColor,
                  ),
                  _CopyButton(
                    label: 'RGB',
                    onPressed: onCopyRGB,
                    backgroundColor: textColor.withOpacity(0.1),
                    textColor: textColor,
                  ),
                  _CopyButton(
                    label: 'HSL',
                    onPressed: onCopyHSL,
                    backgroundColor: textColor.withOpacity(0.1),
                    textColor: textColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CopyButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color textColor;

  const _CopyButton({
    required this.label,
    required this.onPressed,
    required this.backgroundColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 2,
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
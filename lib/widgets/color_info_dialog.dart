import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/color_service.dart';

class ColorInfoDialog extends StatelessWidget {
  final Color color;
  final ColorService colorService = ColorService();

  ColorInfoDialog({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    final colorInfo = colorService.getColorInfo(color);
    final similarColors = colorService.getSimilarColors(color);

    return AlertDialog(
      title: const Text('Información del Color'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Color preview
            Container(
              width: double.infinity,
              height: 80,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
            ),
            const SizedBox(height: 16),

            // Color values
            const Text(
              'Valores del Color:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            
            ...colorInfo.entries.map((entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 60,
                    child: Text(
                      '${entry.key.toUpperCase()}:',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    child: SelectableText(
                      entry.value,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 16),
                    onPressed: () => _copyToClipboard(context, entry.value),
                    tooltip: 'Copiar ${entry.key.toUpperCase()}',
                  ),
                ],
              ),
            )),

            const SizedBox(height: 16),

            // Similar colors
            const Text(
              'Colores Similares:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: similarColors.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => _showColorInfo(context, similarColors[index]),
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: similarColors[index],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }

  void _copyToClipboard(BuildContext context, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copiado: $value'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showColorInfo(BuildContext context, Color color) {
    Navigator.of(context).pop();
    showDialog(
      context: context,
      builder: (context) => ColorInfoDialog(color: color),
    );
  }
}
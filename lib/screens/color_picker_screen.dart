import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'dart:math';
import '../services/color_service.dart';
import '../services/screen_capture_service.dart';
import '../widgets/color_display_widget.dart';
import '../widgets/color_history_widget.dart';
import '../widgets/color_info_dialog.dart';

class ColorPickerScreen extends StatefulWidget {
  const ColorPickerScreen({super.key});

  @override
  State<ColorPickerScreen> createState() => _ColorPickerScreenState();
}

class _ColorPickerScreenState extends State<ColorPickerScreen> {
  Color _currentColor = Colors.red;
  bool _isPaused = false;
  bool _isPickingColor = false;
  final List<Color> _colorHistory = [];
  final ColorService _colorService = ColorService();
  final ScreenCaptureService _screenCaptureService = ScreenCaptureService();

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  void _initializeServices() async {
    await _screenCaptureService.initialize();
  }

  void _startColorPicking() async {
    setState(() {
      _isPickingColor = true;
      _isPaused = false;
    });

    try {
      // Usar el servicio para obtener un color de demostración
      final color = await _screenCaptureService.startColorPicking();
      if (color != null) {
        _updateColor(color);
      } else {
        // Fallback: generar un color de demostración
        final demoColor = _screenCaptureService.generateDemoColor();
        _updateColor(demoColor);
      }
    } catch (e) {
      _showError('Error al capturar color: $e');
      // Usar color de demostración en caso de error
      final demoColor = _screenCaptureService.generateDemoColor();
      _updateColor(demoColor);
    }

    setState(() {
      _isPickingColor = false;
    });
  }

  void _updateColor(Color color) {
    if (!_isPaused) {
      setState(() {
        _currentColor = color;
      });
    }
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
  }

  void _copyColorToClipboard(String format) async {
    String colorValue;
    switch (format) {
      case 'hex':
        colorValue = _colorService.toHex(_currentColor);
        break;
      case 'rgb':
        colorValue = _colorService.toRGB(_currentColor);
        break;
      case 'hsl':
        colorValue = _colorService.toHSL(_currentColor);
        break;
      default:
        colorValue = _colorService.toHex(_currentColor);
    }

    await Clipboard.setData(ClipboardData(text: colorValue));
    
    // Agregar a historial
    if (!_colorHistory.contains(_currentColor)) {
      setState(() {
        _colorHistory.insert(0, _currentColor);
        if (_colorHistory.length > 20) {
          _colorHistory.removeLast();
        }
      });
    }

    _showSnackBar('Color copiado: $colorValue');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _selectFromHistory(Color color) {
    setState(() {
      _currentColor = color;
    });
  }

  void _showColorInfo() {
    showDialog(
      context: context,
      builder: (context) => ColorInfoDialog(color: _currentColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('IA Color Picker'),
        centerTitle: true,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Color Display
            ColorDisplayWidget(
              color: _currentColor,
              isPaused: _isPaused,
              onCopyHex: () => _copyColorToClipboard('hex'),
              onCopyRGB: () => _copyColorToClipboard('rgb'),
              onCopyHSL: () => _copyColorToClipboard('hsl'),
            ),
            
            const SizedBox(height: 20),
            
            // Control Buttons
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: _isPickingColor ? null : _startColorPicking,
                  icon: Icon(_isPickingColor ? Icons.hourglass_empty : Icons.colorize),
                  label: Text(_isPickingColor ? 'Capturando...' : 'Capturar Color'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
                
                ElevatedButton.icon(
                  onPressed: _togglePause,
                  icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
                  label: Text(_isPaused ? 'Reanudar' : 'Pausar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isPaused ? Colors.green : Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),

                ElevatedButton.icon(
                  onPressed: _showColorInfo,
                  icon: const Icon(Icons.info),
                  label: const Text('Información'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Color History
            Expanded(
              child: ColorHistoryWidget(
                colors: _colorHistory,
                onColorSelected: _selectFromHistory,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _screenCaptureService.dispose();
    super.dispose();
  }
}
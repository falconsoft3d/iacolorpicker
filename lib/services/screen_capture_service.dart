import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'dart:math';
import 'package:screen_capturer/screen_capturer.dart';
import 'package:screen_retriever/screen_retriever.dart';

class ScreenCaptureService {
  bool _isInitialized = false;
  
  /// Inicializa el servicio de captura de pantalla
  Future<void> initialize() async {
    try {
      // Verificar si tiene permisos de captura de pantalla
      bool hasPermission = await screenCapturer.isAccessAllowed();
      if (!hasPermission) {
        await screenCapturer.requestAccess();
      }
      _isInitialized = true;
      print('✅ Servicio de captura inicializado correctamente');
    } catch (e) {
      print('❌ Error inicializando captura de pantalla: $e');
      _isInitialized = false;
    }
  }

  /// Verifica si el servicio está inicializado
  bool get isInitialized => _isInitialized;

  /// Captura la pantalla completa y retorna los bytes de la imagen
  Future<Uint8List?> captureScreen() async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final displays = await screenRetriever.getAllDisplays();
      if (displays.isEmpty) return null;

      final primaryDisplay = displays.first;
      
      CapturedData? capturedData = await screenCapturer.capture(
        mode: CaptureMode.screen,
        imagePath: null,
        copyToClipboard: false,
      );

      return capturedData?.imageBytes;
    } catch (e) {
      print('❌ Error capturando pantalla: $e');
      return null;
    }
  }

  /// Obtiene el color de un pixel específico en las coordenadas dadas
  Future<Color?> getPixelColor(double x, double y) async {
    try {
      final imageBytes = await captureScreen();
      if (imageBytes == null) return null;

      // Decodificar la imagen y obtener el color del pixel
      final codec = await ui.instantiateImageCodec(imageBytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (byteData == null) return null;

      // Calcular la posición del pixel en los bytes
      final pixelX = (x * image.width).round().clamp(0, image.width - 1);
      final pixelY = (y * image.height).round().clamp(0, image.height - 1);
      final pixelIndex = (pixelY * image.width + pixelX) * 4;
      
      if (pixelIndex + 3 >= byteData.lengthInBytes) return null;

      final r = byteData.getUint8(pixelIndex);
      final g = byteData.getUint8(pixelIndex + 1);
      final b = byteData.getUint8(pixelIndex + 2);
      final a = byteData.getUint8(pixelIndex + 3);

      return Color.fromARGB(a, r, g, b);
    } catch (e) {
      print('❌ Error obteniendo color del pixel: $e');
      return null;
    }
  }

  /// Inicia el modo de selección de color interactivo
  Future<Color?> startColorPicking() async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      print('🎯 Iniciando selección de color...');
      
      // Verificar permisos nuevamente
      bool hasPermission = await screenCapturer.isAccessAllowed();
      if (!hasPermission) {
        print('⚠️ Solicitando permisos de captura de pantalla...');
        await screenCapturer.requestAccess();
        hasPermission = await screenCapturer.isAccessAllowed();
        
        if (!hasPermission) {
          print('❌ Permisos de captura de pantalla denegados');
          return _generateFallbackColor();
        }
      }

      // Capturar con modo región para permitir selección
      CapturedData? capturedData = await screenCapturer.capture(
        mode: CaptureMode.region,
        imagePath: null,
        copyToClipboard: false,
      );

      if (capturedData != null && capturedData.imageBytes != null) {
        print('✅ Captura exitosa');
        // Obtener el color del centro de la región capturada
        return await _getColorFromCapturedData(capturedData);
      } else {
        print('⚠️ No se pudo capturar, usando color aleatorio');
        return _generateFallbackColor();
      }
    } catch (e) {
      print('❌ Error en selección de color: $e');
      return _generateFallbackColor();
    }
  }

  /// Extrae el color predominante de los datos capturados
  Future<Color?> _getColorFromCapturedData(CapturedData capturedData) async {
    try {
      final imageBytes = capturedData.imageBytes!;
      final codec = await ui.instantiateImageCodec(imageBytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (byteData == null) return null;

      // Obtener el color del centro de la imagen
      final centerX = image.width ~/ 2;
      final centerY = image.height ~/ 2;
      final pixelIndex = (centerY * image.width + centerX) * 4;

      if (pixelIndex + 3 >= byteData.lengthInBytes) return null;

      final r = byteData.getUint8(pixelIndex);
      final g = byteData.getUint8(pixelIndex + 1);
      final b = byteData.getUint8(pixelIndex + 2);
      final a = byteData.getUint8(pixelIndex + 3);

      print('🎨 Color capturado: RGB($r, $g, $b)');
      return Color.fromARGB(a, r, g, b);
    } catch (e) {
      print('❌ Error procesando imagen capturada: $e');
      return null;
    }
  }

  /// Genera un color de respaldo si la captura falla
  Color _generateFallbackColor() {
    final colors = [
      Colors.red,
      Colors.green,
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.cyan,
      Colors.pink,
      Colors.amber,
      Colors.indigo,
      Colors.teal,
      Colors.lime,
      Colors.deepOrange,
      Colors.deepPurple,
      const Color(0xFF8BC34A),
      const Color(0xFF9C27B0),
      const Color(0xFF607D8B),
    ];
    
    return colors[DateTime.now().millisecond % colors.length];
  }

  /// Obtiene información sobre las pantallas disponibles
  Future<List<Map<String, dynamic>>> getScreens() async {
    try {
      final displays = await screenRetriever.getAllDisplays();
      return displays.map((display) => {
        'id': display.id,
        'name': display.name ?? 'Pantalla ${display.id}',
        'width': display.size.width,
        'height': display.size.height,
        'isPrimary': display.id == 0,
      }).toList();
    } catch (e) {
      print('❌ Error obteniendo información de pantallas: $e');
      return [];
    }
  }

  /// Verifica si se tienen los permisos necesarios
  Future<bool> hasScreenCapturePermission() async {
    try {
      return await screenCapturer.isAccessAllowed();
    } catch (e) {
      print('❌ Error verificando permisos: $e');
      return false;
    }
  }

  /// Solicita permisos de captura de pantalla
  Future<bool> requestScreenCapturePermission() async {
    try {
      await screenCapturer.requestAccess();
      return await screenCapturer.isAccessAllowed();
    } catch (e) {
      print('❌ Error solicitando permisos: $e');
      return false;
    }
  }

  /// Genera colores aleatorios para demostración
  Color generateDemoColor() {
    return _generateFallbackColor();
  }

  /// Limpia los recursos utilizados
  void dispose() {
    _isInitialized = false;
  }
}
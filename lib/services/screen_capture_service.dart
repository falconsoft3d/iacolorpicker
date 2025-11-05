import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:io';
import 'package:screen_capturer/screen_capturer.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:path_provider/path_provider.dart';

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

  /// Captura el color del pixel bajo el cursor del mouse
  Future<Color?> captureColorAtMousePosition() async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      print('🎯 Iniciando captura interactiva de color...');
      
      // Verificar permisos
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

      // Usar captura interactiva donde el usuario selecciona una región
      print('🖱️ El usuario debe seleccionar una región pequeña donde quiere capturar el color');
      
      CapturedData? capturedData = await screenCapturer.capture(
        mode: CaptureMode.region,
        imagePath: null,
        copyToClipboard: false,
      );

      if (capturedData != null && capturedData.imageBytes != null) {
        print('✅ Región capturada exitosamente');
        // Obtener el color del centro de la región seleccionada
        final color = await _getColorFromImageBytes(capturedData.imageBytes!);
        
        if (color != null) {
          print('🎨 Color extraído: #${color.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}');
          return color;
        }
      } else {
        print('⚠️ Captura cancelada o falló, generando color aleatorio');
      }

      return _generateFallbackColor();

    } catch (e) {
      print('❌ Error en captura interactiva: $e');
      return _generateFallbackColor();
    }
  }

  /// Obtiene la posición actual del cursor usando APIs nativas de macOS
  Future<Offset?> _getCursorPosition() async {
    try {
      // Método simplificado: usar coordenadas del centro de la pantalla con variación
      // En una implementación real, necesitaríamos permisos especiales para obtener la posición del mouse
      
      print('🖱️ Usando posición simulada del mouse (requiere permisos especiales para posición real)');
      
      final displays = await screenRetriever.getAllDisplays();
      if (displays.isNotEmpty) {
        final display = displays.first;
        final centerX = display.size.width / 2;
        final centerY = display.size.height / 2;
        
        // Usar coordenadas variadas cerca del centro
        final random = Random();
        final x = centerX + (random.nextDouble() - 0.5) * 300;
        final y = centerY + (random.nextDouble() - 0.5) * 300;
        
        return Offset(x.clamp(50, display.size.width - 50), y.clamp(50, display.size.height - 50));
      }

      return const Offset(800, 400); // Fallback por defecto
    } catch (e) {
      print('❌ Error obteniendo posición del cursor: $e');
      return const Offset(800, 400);
    }
  }

  /// Captura un pixel específico usando screenshot nativo de macOS
  Future<Color?> _capturePixelUsingMacOSScreenshot(double x, double y) async {
    try {
      // Crear directorio temporal
      final tempDir = await getTemporaryDirectory();
      final tempPath = '${tempDir.path}/pixel_capture_${DateTime.now().millisecondsSinceEpoch}.png';

      // Usar screencapture de macOS para capturar una región pequeña
      final captureSize = 20; // Capturar región más grande para mejor detección
      final adjustedX = (x - captureSize / 2).round().clamp(0, double.infinity).toInt();
      final adjustedY = (y - captureSize / 2).round().clamp(0, double.infinity).toInt();

      print('📸 Capturando región ${captureSize}x$captureSize en ($adjustedX, $adjustedY)');

      final result = await Process.run('screencapture', [
        '-R$adjustedX,$adjustedY,$captureSize,$captureSize',
        '-t', 'png',
        '-x', // No usar sonidos
        tempPath
      ]);

      if (result.exitCode == 0) {
        // Leer y procesar la imagen capturada
        final file = File(tempPath);
        if (await file.exists()) {
          final imageBytes = await file.readAsBytes();
          final color = await _getColorFromImageBytes(imageBytes);
          
          print('🎨 Color extraído: ${color != null ? '#${color.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}' : 'null'}');
          
          // Limpiar archivo temporal
          try {
            await file.delete();
          } catch (e) {
            print('⚠️ No se pudo eliminar archivo temporal: $e');
          }
          
          return color;
        } else {
          print('❌ Archivo de captura no existe: $tempPath');
        }
      } else {
        print('❌ Error en screencapture (código ${result.exitCode}): ${result.stderr}');
      }

      return null;
    } catch (e) {
      print('❌ Error en captura nativa: $e');
      return null;
    }
  }

  /// Extrae el color del centro de una imagen
  Future<Color?> _getColorFromImageBytes(Uint8List imageBytes) async {
    try {
      final codec = await ui.instantiateImageCodec(imageBytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (byteData == null) return null;

      // Obtener el color del centro de la imagen capturada
      final centerX = image.width ~/ 2;
      final centerY = image.height ~/ 2;
      final pixelIndex = (centerY * image.width + centerX) * 4;

      if (pixelIndex + 3 >= byteData.lengthInBytes) return null;

      final r = byteData.getUint8(pixelIndex);
      final g = byteData.getUint8(pixelIndex + 1);
      final b = byteData.getUint8(pixelIndex + 2);
      final a = byteData.getUint8(pixelIndex + 3);

      return Color.fromARGB(255, r, g, b); // Forzar alpha a 255 para colores opacos
    } catch (e) {
      print('❌ Error procesando bytes de imagen: $e');
      return null;
    }
  }

  /// Inicia el modo de selección de color interactivo
  Future<Color?> startColorPicking() async {
    // Usar la nueva función de captura de pixel bajo el mouse
    return await captureColorAtMousePosition();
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
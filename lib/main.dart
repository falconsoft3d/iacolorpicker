import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart';
import 'services/screen_capture_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Configuración de la ventana para macOS
  await windowManager.ensureInitialized();
  
  WindowOptions windowOptions = const WindowOptions(
    size: Size(450, 650),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.normal,
    windowButtonVisibility: true,
    title: 'IA Color Picker',
    minimumSize: Size(400, 500),
    maximumSize: Size(600, 800),
  );
  
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });
  
  runApp(const ColorPickerApp());
}

class ColorPickerApp extends StatelessWidget {
  const ColorPickerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IA Color Picker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.light,
        // Tema optimizado para macOS
        fontFamily: '.SF Pro Text', // Fuente nativa de macOS
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: '.SF Pro Text',
      ),
      home: const ColorPickerScreen(),
    );
  }
}

class ColorPickerScreen extends StatefulWidget {
  const ColorPickerScreen({super.key});

  @override
  State<ColorPickerScreen> createState() => _ColorPickerScreenState();
}

class _ColorPickerScreenState extends State<ColorPickerScreen> {
  Color _currentColor = Colors.blue;
  bool _isPaused = false;
  bool _isPickingColor = false;
  bool _hasPermissions = false;
  final List<Color> _colorHistory = [];
  final ScreenCaptureService _screenCaptureService = ScreenCaptureService();

  // Colores predefinidos para mejor demostración
  final List<Color> _demoColors = [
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
    const Color(0xFF795548),
    const Color(0xFF9E9E9E),
    const Color(0xFF3F51B5),
    const Color(0xFF009688),
    const Color(0xFFFF5722),
    const Color(0xFF4CAF50),
    const Color(0xFFF44336),
    const Color(0xFF2196F3),
    const Color(0xFFFF9800),
    const Color(0xFFE91E63),
    const Color(0xFF00BCD4),
    const Color(0xFFCDDC39),
  ];

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  Future<void> _initializeService() async {
    await _screenCaptureService.initialize();
    final hasPermissions = await _screenCaptureService.hasScreenCapturePermission();
    setState(() {
      _hasPermissions = hasPermissions;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('IA Color Picker'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            icon: Icon(_hasPermissions ? Icons.check_circle : Icons.security),
            onPressed: _hasPermissions ? null : _requestPermissions,
            tooltip: _hasPermissions ? 'Permisos concedidos' : 'Solicitar permisos',
            color: _hasPermissions ? Colors.green : Colors.orange,
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showAboutDialog,
            tooltip: 'Acerca de',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Indicador de permisos
            if (!_hasPermissions)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.orange.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Se necesitan permisos de captura de pantalla para seleccionar colores',
                        style: TextStyle(
                          color: Colors.orange.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _requestPermissions,
                      child: const Text('Conceder'),
                    ),
                  ],
                ),
              ),

            // Color Display Card
            Card(
              elevation: 8,
              shadowColor: Colors.black26,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: double.infinity,
                height: 220,
                decoration: BoxDecoration(
                  color: _currentColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _currentColor.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Indicador de pausa
                    if (_isPaused)
                      Positioned(
                        top: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.orange,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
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
                          // Valor HEX
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _getHexColor(_currentColor),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Menlo', // Fuente monospace de macOS
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          
                          // Valor RGB
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _getRGBColor(_currentColor),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontFamily: 'Menlo',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Botones principales
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildControlButton(
                  icon: _isPickingColor ? Icons.hourglass_empty : Icons.colorize,
                  label: _isPickingColor ? 'Capturando...' : 'Capturar Color',
                  onPressed: _isPickingColor ? null : (_hasPermissions ? _captureColorFromScreen : _generateRandomColor),
                  backgroundColor: _hasPermissions ? Colors.red.shade600 : Colors.blue,
                  tooltip: _hasPermissions ? 'Captura el color exacto donde está el mouse' : 'Generar color aleatorio',
                ),
                
                _buildControlButton(
                  icon: _isPaused ? Icons.play_arrow : Icons.pause,
                  label: _isPaused ? 'Reanudar' : 'Pausar',
                  onPressed: _togglePause,
                  backgroundColor: _isPaused ? Colors.green : Colors.orange,
                  tooltip: _isPaused ? 'Reanudar actualizaciones' : 'Pausar actualizaciones',
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Botón secundario
            if (!_hasPermissions)
              _buildControlButton(
                icon: Icons.palette,
                label: 'Color Aleatorio',
                onPressed: _isPickingColor ? null : _generateRandomColor,
                backgroundColor: Colors.purple,
                tooltip: 'Generar un color aleatorio',
              ),
            
            const SizedBox(height: 20),
            
            // Botones de copia
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildCopyButton(
                  label: 'Copiar HEX',
                  value: _getHexColor(_currentColor),
                  icon: Icons.tag,
                ),
                _buildCopyButton(
                  label: 'Copiar RGB',
                  value: _getRGBColor(_currentColor),
                  icon: Icons.palette,
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Historial de colores
            if (_colorHistory.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.history, size: 20, color: Colors.grey),
                        const SizedBox(width: 8),
                        const Text(
                          'Historial de Colores',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${_colorHistory.length} colores',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 60,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _colorHistory.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: _buildHistoryColorItem(_colorHistory[index]),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    required Color backgroundColor,
    String? tooltip,
  }) {
    return Tooltip(
      message: tooltip ?? label,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 3,
        ),
      ),
    );
  }

  Widget _buildCopyButton({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return ElevatedButton.icon(
      onPressed: () => _copyToClipboard(value),
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey[800],
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        elevation: 2,
      ),
    );
  }

  Widget _buildHistoryColorItem(Color color) {
    return GestureDetector(
      onTap: () => _selectHistoryColor(color),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Colors.white,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: Colors.grey.shade300,
              width: 1,
            ),
          ),
        ),
      ),
    );
  }

  /// Captura color real de la pantalla usando el mouse
  Future<void> _captureColorFromScreen() async {
    setState(() {
      _isPickingColor = true;
    });

    try {
      print('🎯 Iniciando captura de color de pantalla...');
      
      // Mostrar instrucciones claras
      _showCaptureInstructions();
      
      // Esperar un momento para que el usuario lea las instrucciones
      await Future.delayed(const Duration(milliseconds: 1500));
      
      final color = await _screenCaptureService.startColorPicking();
      
      if (color != null && !_isPaused) {
        setState(() {
          _currentColor = color;
        });
        print('✅ Color capturado exitosamente: ${_getHexColor(color)}');
        
        // Mostrar confirmación
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('✅ Color capturado: ${_getHexColor(color)}'),
                ],
              ),
              backgroundColor: Colors.green.shade700,
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        print('⚠️ No se pudo capturar color o está pausado');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('⚠️ No se pudo capturar el color. Verifica los permisos.'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error durante captura: $e');
      _showErrorDialog('Error al capturar color: $e');
    }

    setState(() {
      _isPickingColor = false;
    });
  }

  void _showCaptureInstructions() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.crop_free, color: Colors.white),
            SizedBox(width: 8),
            Expanded(
              child: Text('Selecciona una pequeña región en la pantalla donde quieres capturar el color'),
            ),
          ],
        ),
        backgroundColor: Colors.blue.shade700,
        duration: const Duration(seconds: 5),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _generateRandomColor() async {
    setState(() {
      _isPickingColor = true;
    });

    // Simular tiempo de "captura"
    await Future.delayed(const Duration(milliseconds: 800));

    if (!_isPaused) {
      final randomColor = _demoColors[DateTime.now().millisecond % _demoColors.length];
      setState(() {
        _currentColor = randomColor;
      });
    }

    setState(() {
      _isPickingColor = false;
    });
  }

  Future<void> _requestPermissions() async {
    final granted = await _screenCaptureService.requestScreenCapturePermission();
    setState(() {
      _hasPermissions = granted;
    });
    
    if (granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Permisos de captura concedidos'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      _showPermissionDialog();
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permisos Requeridos'),
        content: const Text(
          'Para capturar colores de la pantalla, necesitas conceder permisos de captura de pantalla.\n\n'
          'Ve a Configuración del Sistema > Privacidad y Seguridad > Grabación de Pantalla y habilita la aplicación.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
    
    // Feedback háptico en macOS (si está disponible)
    HapticFeedback.lightImpact();
  }

  void _copyToClipboard(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    
    // Agregar a historial
    if (!_colorHistory.contains(_currentColor)) {
      setState(() {
        _colorHistory.insert(0, _currentColor);
        if (_colorHistory.length > 15) {
          _colorHistory.removeLast();
        }
      });
    }

    // Mostrar notificación
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Copiado: $value'),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
    
    // Feedback háptico
    HapticFeedback.selectionClick();
  }

  void _selectHistoryColor(Color color) {
    if (!_isPaused) {
      setState(() {
        _currentColor = color;
      });
      HapticFeedback.selectionClick();
    }
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('IA Color Picker para macOS'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Una aplicación nativa para macOS que captura y gestiona colores.\n',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const Text('Características:'),
            const SizedBox(height: 8),
            const Text('• 🎯 Captura de colores con el mouse'),
            const Text('• 🎨 Generador de colores aleatorios'),
            const Text('• ⏸️ Función de pausa'),
            const Text('• 📋 Copia en formatos HEX y RGB'),
            const Text('• 📚 Historial de colores'),
            const Text('• 🖥️ Interfaz optimizada para macOS'),
            const Text('• ✨ Feedback háptico'),
            const SizedBox(height: 12),
            Text(
              'Versión 1.0.0',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  String _getHexColor(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
  }

  String _getRGBColor(Color color) {
    return 'rgb(${color.red}, ${color.green}, ${color.blue})';
  }

  @override
  void dispose() {
    _screenCaptureService.dispose();
    super.dispose();
  }
}
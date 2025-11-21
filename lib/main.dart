import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Color Picker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto', // Using default, but aiming for clean sans-serif
      ),
      home: const ColorPickerHome(),
    );
  }
}

class ColorPickerHome extends StatefulWidget {
  const ColorPickerHome({super.key});

  @override
  State<ColorPickerHome> createState() => _ColorPickerHomeState();
}

class _ColorPickerHomeState extends State<ColorPickerHome> {
  static const platform = MethodChannel('com.example.macColorPicker/picker');
  
  // Initial color similar to the design
  Color _currentColor = const Color(0xFF5CABF0); 
  
  // Individual RGB values for sliders
  double _r = 92;
  double _g = 171;
  double _b = 240;

  @override
  void initState() {
    super.initState();
    _updateColorFromRGB();
  }

  void _updateColorFromRGB() {
    setState(() {
      _currentColor = Color.fromARGB(255, _r.round(), _g.round(), _b.round());
    });
  }

  void _updateRGBFromColor(Color color) {
    setState(() {
      _currentColor = color;
      _r = color.red.toDouble();
      _g = color.green.toDouble();
      _b = color.blue.toDouble();
    });
  }

  Future<void> _pickColor() async {
    try {
      final int? result = await platform.invokeMethod('pickColor');
      if (result != null) {
        _updateRGBFromColor(Color(result));
      }
    } on PlatformException catch (_) {
      // Handle error
    }
  }

  void _copyToClipboard() {
    String hexCode = '#${_currentColor.value.toRadixString(16).substring(2).toUpperCase()}';
    Clipboard.setData(ClipboardData(text: hexCode));
  }

  @override
  Widget build(BuildContext context) {
    // The design has a specific blue background. 
    // We'll use the current color as the background or a fixed blue if the user wants the *app* to look like the image.
    // The image shows the app ITSELF is blue. 
    // Let's assume the app background is fixed blue (like the screenshot) and the sliders control a color?
    // OR, more likely for a color picker, the background reflects the color.
    // HOWEVER, the user said "I want the design to be like the attached". 
    // The attached image has a blue background. Let's stick to a nice blue background for the app UI, 
    // and maybe the sliders control the "selected" color which is shown somewhere else?
    // Actually, in the image, the sliders seem to match the background color? 
    // Wait, the sliders in the image are Red, Green, Blue. The background is blue.
    // Let's make the background the selected color. That makes the most sense for a color picker.
    
    final textColor = _currentColor.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    final iconColor = textColor.withOpacity(0.7);

    return Scaffold(
      backgroundColor: _currentColor,
      body: Column(
        children: [
          // Top Bar (Traffic lights are handled by macOS, we just need spacing)
          // And the toolbar icons
          Container(
            height: 40,
            padding: const EdgeInsets.only(left: 70, right: 16), // Space for traffic lights
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                _buildIcon(Icons.colorize, onTap: _pickColor), // Pick color
              ],
            ),
          ),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
              child: Row(
                children: [
                  // Sliders Column
                  Expanded(
                    flex: 2,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildSliderRow(Colors.redAccent, _r, (v) {
                          setState(() => _r = v);
                          _updateColorFromRGB();
                        }),
                        const SizedBox(height: 12),
                        _buildSliderRow(Colors.lightGreenAccent, _g, (v) {
                          setState(() => _g = v);
                          _updateColorFromRGB();
                        }),
                        const SizedBox(height: 12),
                        _buildSliderRow(Colors.lightBlueAccent, _b, (v) {
                          setState(() => _b = v);
                          _updateColorFromRGB();
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  // Values Column
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildValueText(_r.round().toString()),
                      const SizedBox(height: 20),
                      _buildValueText(_g.round().toString()),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _buildValueText(_b.round().toString()),
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: _copyToClipboard,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                '#${_currentColor.value.toRadixString(16).substring(2).toUpperCase()}',
                                style: TextStyle(
                                  fontFamily: 'Courier New',
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIcon(IconData icon, {VoidCallback? onTap}) {
    final textColor = _currentColor.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    return IconButton(
      icon: Icon(icon, size: 18, color: textColor.withOpacity(0.6)),
      onPressed: onTap ?? () {},
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
      splashRadius: 16,
    );
  }

  Widget _buildSliderRow(Color activeColor, double value, ValueChanged<double> onChanged) {
    return SizedBox(
      height: 24,
      child: SliderTheme(
        data: SliderThemeData(
          trackHeight: 4,
          activeTrackColor: activeColor,
          inactiveTrackColor: Colors.black.withOpacity(0.1),
          thumbColor: Colors.white,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
        ),
        child: Slider(
          value: value,
          min: 0,
          max: 255,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildValueText(String text) {
    final textColor = _currentColor.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    return SizedBox(
      height: 24,
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: textColor.withOpacity(0.8),
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

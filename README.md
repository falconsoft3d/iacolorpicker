# IA Color Picker

Un color picker multiplataforma desarrollado en Flutter que funciona en Mac y Windows. Permite capturar colores de la pantalla y obtener sus valores en diferentes formatos (HEX, RGB, HSL).

## Características

- 🎨 **Captura de colores**: Selecciona cualquier color de tu pantalla
- ⏸️ **Función de pausa**: Pausa la captura cuando copias un color
- 📋 **Múltiples formatos**: HEX, RGB, HSL
- 📱 **Interfaz intuitiva**: Diseño moderno y fácil de usar
- 📚 **Historial de colores**: Guarda los últimos 20 colores capturados
- 🖥️ **Multiplataforma**: Funciona en macOS y Windows

## Instalación

### Prerrequisitos

1. Flutter SDK (versión 3.0 o superior)
2. Para macOS: Xcode
3. Para Windows: Visual Studio con soporte para C++

### Configuración

1. Clona el repositorio:
```bash
git clone <tu-repositorio>
cd iacolorpicker
```

2. Instala las dependencias:
```bash
flutter pub get
```

3. Ejecuta la aplicación:

Para macOS:
```bash
flutter run -d macos
```

Para Windows:
```bash
flutter run -d windows
```

## Uso

1. **Capturar Color**: Haz clic en "Capturar Color" para iniciar la selección
2. **Pausar**: Usa el botón "Pausar" para congelar el color actual
3. **Copiar**: Haz clic en HEX, RGB o HSL para copiar el valor al portapapeles
4. **Historial**: Ve tus colores anteriores en la sección de historial

## Permisos

### macOS
La aplicación solicitará automáticamente permisos de captura de pantalla la primera vez que se ejecute.

### Windows
No se requieren permisos especiales.

## Dependencias Principales

- `flutter`: Framework principal
- `screen_capturer`: Captura de pantalla
- `window_manager`: Gestión de ventanas
- `clipboard`: Operaciones del portapapeles
- `hotkey_manager`: Atajos de teclado

## Estructura del Proyecto

```
lib/
├── main.dart                 # Punto de entrada
├── color_picker_app.dart     # Configuración de la app
├── screens/
│   └── color_picker_screen.dart  # Pantalla principal
├── services/
│   ├── color_service.dart         # Lógica de conversión de colores
│   └── screen_capture_service.dart # Lógica de captura
└── widgets/
    ├── color_display_widget.dart  # Widget de visualización
    └── color_history_widget.dart  # Widget del historial
```

## Compilación

### Para macOS:
```bash
flutter build macos --release
```

### Para Windows:
```bash
flutter build windows --release
```

## Contribuir

1. Fork el proyecto
2. Crea una rama para tu característica (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## Autor

- **Tu Nombre** - [falconsoft3d](https://github.com/falconsoft3d)

---

**Nota**: Esta aplicación está en desarrollo activo. Las características pueden cambiar en futuras versiones.